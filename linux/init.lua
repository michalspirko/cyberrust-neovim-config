-- CyberRust Neovim configuration (standalone)
-- Designed for Omarchy/Linux. Requires git; optional external tools are noted below.
-- To use as your main config, back up ~/.config/nvim first, then copy this file there
-- as init.lua and place colors/cyberrust.lua beside it in ~/.config/nvim/colors/.

-- Leader key must be set before plugins load.
vim.g.mapleader = ' '

-- Options
vim.o.number = true
vim.o.relativenumber = true
vim.o.ruler = false
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.list = true
vim.o.wrap = true
vim.o.linebreak = true
vim.o.breakindent = true
vim.o.showbreak = '↪ '
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.confirm = true
vim.o.undofile = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.foldlevelstart = 99
vim.o.spelllang = 'en,sk,de'
-- Leave shell options at Neovim/Linux defaults.

-- Keymaps
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')
vim.keymap.set({ 'n', 'v' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set({ 'n', 'v' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set({ 'n', 'v' }, '<Down>', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set({ 'n', 'v' }, '<Up>', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
for _, mode in ipairs({ 't', 'i' }) do
  vim.keymap.set(mode, '<A-h>', '<C-\\><C-n><C-w>h')
  vim.keymap.set(mode, '<A-j>', '<C-\\><C-n><C-w>j')
  vim.keymap.set(mode, '<A-k>', '<C-\\><C-n><C-w>k')
  vim.keymap.set(mode, '<A-l>', '<C-\\><C-n><C-w>l')
end
for key, direction in pairs({ h = 'h', j = 'j', k = 'k', l = 'l' }) do
  vim.keymap.set('n', '<A-' .. key .. '>', '<C-w>' .. direction)
end

local spell_languages = {
  e = { 'en', 'English' },
  k = { 'sk', 'Slovak' },
  d = { 'de', 'German' },
  a = { 'en,sk,de', 'English + Slovak + German' },
}
for key, lang in pairs(spell_languages) do
  vim.keymap.set('n', '<leader>l' .. key, function()
    vim.opt_local.spelllang = lang[1]
    vim.opt_local.spell = true
    print('Spell language: ' .. lang[2])
  end, { desc = 'Spell language: ' .. lang[2] })
end

-- Use the Linux desktop clipboard (on Omarchy/Wayland, install wl-clipboard if needed).
vim.o.clipboard = 'unnamedplus'

-- Start in the home directory only when launched without a file.
vim.api.nvim_create_autocmd('VimEnter', {
  desc = 'Start in home directory when no file is given',
  callback = function()
    if vim.fn.argc() == 0 then
      vim.cmd.cd(vim.fn.expand('~'))
    end
  end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight yanked text',
  callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold' }, {
  desc = 'Check whether files changed outside Neovim',
  callback = function()
    if vim.fn.mode() ~= 'c' then vim.cmd('checktime') end
  end,
})

local autosave_enabled = true
vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged', 'FocusLost', 'BufLeave' }, {
  desc = 'Auto-save modified named files',
  callback = function(event)
    if not autosave_enabled then return end
    local buf = event.buf
    if vim.bo[buf].buftype ~= '' or not vim.bo[buf].modifiable or not vim.bo[buf].modified then return end
    if vim.api.nvim_buf_get_name(buf) == '' then return end
    vim.api.nvim_buf_call(buf, function() vim.cmd('silent! update') end)
  end,
})
vim.keymap.set('n', '<leader>ua', function()
  autosave_enabled = not autosave_enabled
  print('Auto-save: ' .. (autosave_enabled and 'ON' or 'OFF'))
end, { desc = 'Toggle auto-save' })

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Enable spell checking in prose files',
  pattern = { 'markdown', 'text', 'gitcommit' },
  callback = function() vim.opt_local.spell = true end,
})

local function fold_from(level)
  vim.opt_local.foldlevel = level - 1
  vim.cmd('normal! zX')
end
vim.api.nvim_create_autocmd('FileType', {
  desc = 'Markdown highlighting, folding and fold keys',
  pattern = 'markdown',
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
    vim.opt_local.foldmethod = 'expr'
    vim.opt_local.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.opt_local.foldtext = ''
    local function map(lhs, fn, desc)
      vim.keymap.set('n', lhs, fn, { buffer = args.buf, desc = desc })
    end
    map('<CR>', function()
      if vim.fn.foldlevel(vim.fn.line('.')) == 0 then print('No fold here') else vim.cmd('normal! za') end
    end, 'Toggle fold')
    map('<leader>z1', function() fold_from(1) end, 'Fold all headings')
    map('<leader>z2', function() fold_from(2) end, 'Fold from level 2')
    map('<leader>z3', function() fold_from(3) end, 'Fold from level 3')
    map('<leader>zu', function() vim.cmd('normal! zR') end, 'Unfold all')
  end,
})

-- Bootstrap lazy.nvim so this config does not depend on Omarchy's LazyVim setup.
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ 'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', lazypath })
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  { 'ibhagwan/fzf-lua' },
  { 'nvim-mini/mini.files' },
  { 'folke/which-key.nvim' },
  { 'MeanderingProgrammer/render-markdown.nvim', dependencies = { 'nvim-treesitter/nvim-treesitter' } },
  { 'HakonHarnes/img-clip.nvim' },
  { 'mfussenegger/nvim-lint' },
  { 'stevearc/conform.nvim' },
})

-- Theme (copy colors/cyberrust.lua into this config's colors/ directory).
vim.cmd.colorscheme('cyberrust')

require('which-key').setup({})
require('which-key').add({
  { '<leader>f', group = 'Find' },
  { '<leader>i', group = 'Images' },
  { '<leader>l', group = 'Spell language' },
  { '<leader>m', group = 'Markdown' },
  { '<leader>u', group = 'Toggles' },
  { '<leader>z', group = 'Folds' },
})

require('fzf-lua').setup({ fzf_colors = true })
vim.keymap.set('n', '<leader>ff', function() require('fzf-lua').files() end, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', function() require('fzf-lua').live_grep() end, { desc = 'Search text in files' })
vim.keymap.set('n', '<leader>fb', function() require('fzf-lua').buffers() end, { desc = 'Open buffers' })
vim.keymap.set('n', '<leader>fr', function() require('fzf-lua').oldfiles() end, { desc = 'Recent files' })
vim.keymap.set('n', '<leader>fh', function() require('fzf-lua').help_tags() end, { desc = 'Search help' })

require('mini.files').setup({})
vim.keymap.set('n', '<leader>e', function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then require('mini.files').open(vim.fn.getcwd()) else require('mini.files').open(path, false) end
end, { desc = 'File explorer (current file)' })
vim.keymap.set('n', '<leader>E', function() require('mini.files').open(vim.fn.getcwd()) end,
  { desc = 'File explorer (working folder)' })

local function icon(code) return vim.fn.nr2char(code) .. ' ' end
require('render-markdown').setup({
  file_types = { 'markdown' },
  sign = { enabled = false },
  heading = { icons = {
    icon(0xF03A4), icon(0xF03A7), icon(0xF03AA),
    icon(0xF03AD), icon(0xF03B1), icon(0xF03B3),
  } },
  checkbox = {
    unchecked = { icon = icon(0xF0131) },
    checked = { icon = icon(0xF0C52) },
  },
})
vim.keymap.set('n', '<leader>um', '<cmd>RenderMarkdown toggle<cr>', { desc = 'Toggle Markdown rendering' })

-- img-clip uses the system clipboard. For images on Wayland, ensure wl-clipboard is installed.
require('img-clip').setup({
  default = {
    use_absolute_path = false,
    relative_to_current_file = true,
    dir_path = 'img',
    prompt_for_file_name = false,
    file_name = '%y%m%d-%H%M%S',
    drag_and_drop = { verbose = false },
  },
  filetypes = { markdown = { url_encode_path = true, template = '![Image](./$FILE_PATH)' } },
})
vim.keymap.set('n', '<leader>ip', '<cmd>PasteImage<cr>', { desc = 'Paste image from clipboard' })

vim.diagnostic.config({ virtual_text = true, severity_sort = true })
require('lint').linters_by_ft = { markdown = { 'markdownlint-cli2' } }
local markdownlint = require('lint').linters['markdownlint-cli2']
markdownlint.args = { '--config', vim.fn.expand('~/.markdownlint-cli2.jsonc'), '-' }
vim.api.nvim_create_autocmd({ 'BufReadPost', 'FileType', 'BufWritePost', 'InsertLeave', 'TextChanged' }, {
  desc = 'Lint Markdown files',
  callback = function() require('lint').try_lint() end,
})

require('conform').setup({
  formatters_by_ft = { markdown = { 'markdownlint-cli2' } },
  formatters = {
    ['markdownlint-cli2'] = {
      prepend_args = { '--config', vim.fn.expand('~/.markdownlint-cli2.jsonc') },
    },
  },
})
vim.keymap.set('n', '<leader>mf', function()
  require('conform').format({ lsp_format = 'never' })
end, { desc = 'Format Markdown (fix lint problems)' })
