-- init.lua
--
-- Sections:
--   1. Leader key
--   2. Options
--   3. Keymaps
--   4. Autocommands
--   5. Plugins (install list, colorscheme, then one block per plugin)

-- 1. LEADER KEY ---------------------------------------------------------------
-- Must be set before plugins are loaded.
vim.g.mapleader = ' '

-- 2. OPTIONS ------------------------------------------------------------------
-- See `:h option-list`. Use `:h 'optionname'` for help on a single option.

-- Line numbers: absolute on the current line, relative on all the others
vim.o.number = true
vim.o.relativenumber = true
vim.o.ruler = false -- no line/column info in the statusline

-- Display
vim.o.cursorline = true -- highlight the current line
vim.o.scrolloff = 10 -- keep 10 lines visible above/below the cursor
vim.o.list = true -- show tabs and trailing spaces

-- Wrapping: break at words, keep the indent, mark continuation lines
vim.o.wrap = true
vim.o.linebreak = true
vim.o.breakindent = true
vim.o.showbreak = '↪ '

-- Searching: ignore case unless the search contains a capital letter
vim.o.ignorecase = true
vim.o.smartcase = true

-- Files
vim.o.confirm = true -- ask to save instead of failing on :q with unsaved changes
vim.o.undofile = true -- keep undo history after closing a file

-- Windows
vim.o.splitright = true
vim.o.splitbelow = true

-- Folding: files open fully expanded (Markdown folding is set up below)
vim.o.foldlevelstart = 99

-- Spelling: default language (switch per file with <leader>l keys)
vim.o.spelllang = 'en,sk,de'

-- Shell: use PowerShell 7 for :! and other external commands
vim.o.shell = 'pwsh'
vim.o.shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;'
vim.o.shellredir = '2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode'
vim.o.shellpipe = '2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode'
vim.o.shellquote = ''
vim.o.shellxquote = ''

-- 3. KEYMAPS ------------------------------------------------------------------

-- Leave terminal mode with <Esc>
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>')

-- Move by screen lines instead of logical lines (for wrapped text)
vim.keymap.set({ 'n', 'v' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set({ 'n', 'v' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set({ 'n', 'v' }, '<Down>', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
vim.keymap.set({ 'n', 'v' }, '<Up>', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Alt + h/j/k/l: move between windows
vim.keymap.set({ 't', 'i' }, '<A-h>', '<C-\\><C-n><C-w>h')
vim.keymap.set({ 't', 'i' }, '<A-j>', '<C-\\><C-n><C-w>j')
vim.keymap.set({ 't', 'i' }, '<A-k>', '<C-\\><C-n><C-w>k')
vim.keymap.set({ 't', 'i' }, '<A-l>', '<C-\\><C-n><C-w>l')
vim.keymap.set('n', '<A-h>', '<C-w>h')
vim.keymap.set('n', '<A-j>', '<C-w>j')
vim.keymap.set('n', '<A-k>', '<C-w>k')
vim.keymap.set('n', '<A-l>', '<C-w>l')

-- Spell language for the current file: <leader>l + e / k / d / a
local spell_languages = {
  e = { 'en', 'English' },
  k = { 'sk', 'Slovak' },
  d = { 'de', 'German' },
  a = { 'en,sk,de', 'English + Slovak + German' }, -- a word valid in any language passes
}
for key, lang in pairs(spell_languages) do
  vim.keymap.set('n', '<leader>l' .. key, function()
    vim.opt_local.spelllang = lang[1]
    vim.opt_local.spell = true
    print('Spell language: ' .. lang[2])
  end, { desc = 'Spell language: ' .. lang[2] })
end

-- 4. AUTOCOMMANDS -------------------------------------------------------------

-- Start in My Drive when Neovim is opened without a file
vim.api.nvim_create_autocmd('VimEnter', {
  desc = 'Start in My Drive',
  callback = function()
    if vim.fn.argc() == 0 then
      vim.cmd.cd('C:/Users/mspir/My Drive')
    end
  end,
})

-- Sync the clipboard with Windows (set after UIEnter to keep startup fast)
vim.api.nvim_create_autocmd('UIEnter', {
  callback = function()
    vim.o.clipboard = 'unnamedplus'
  end,
})

-- Highlight text briefly when yanking
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Reload files that changed on disk (Google Drive may sync edits from another device)
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold' }, {
  desc = 'Check if files changed outside Neovim',
  callback = function()
    if vim.fn.mode() ~= 'c' then
      vim.cmd('checktime')
    end
  end,
})

-- Auto-save real files; toggle with <leader>ua
local autosave_enabled = true

vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged', 'FocusLost', 'BufLeave' }, {
  desc = 'Auto-save real files when they change',
  callback = function(event)
    if not autosave_enabled then
      return
    end
    local buf = event.buf
    -- Only normal, named, editable, modified files (skips explorer, help, terminals, etc.)
    if vim.bo[buf].buftype ~= '' or not vim.bo[buf].modifiable or not vim.bo[buf].modified then
      return
    end
    if vim.api.nvim_buf_get_name(buf) == '' then
      return
    end
    vim.api.nvim_buf_call(buf, function()
      vim.cmd('silent! update')
    end)
  end,
})

vim.keymap.set('n', '<leader>ua', function()
  autosave_enabled = not autosave_enabled
  print('Auto-save: ' .. (autosave_enabled and 'ON' or 'OFF'))
end, { desc = 'Toggle auto-save' })

-- Spell checking in prose files
vim.api.nvim_create_autocmd('FileType', {
  desc = 'Turn on spell check for prose files',
  pattern = { 'markdown', 'text', 'gitcommit' },
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Markdown files: treesitter highlighting, folding by heading, fold keys
local function fold_from(level)
  -- Fold everything from this heading level down (1 = all headings)
  vim.opt_local.foldlevel = level - 1
  vim.cmd('normal! zX')
end

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Markdown: highlighting, folding and fold keys',
  pattern = 'markdown',
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)

    vim.opt_local.foldmethod = 'expr'
    vim.opt_local.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    vim.opt_local.foldtext = '' -- a closed fold shows the heading line itself

    local function map(lhs, fn, desc)
      vim.keymap.set('n', lhs, fn, { buffer = args.buf, desc = desc })
    end
    map('<CR>', function()
      if vim.fn.foldlevel(vim.fn.line('.')) == 0 then
        print('No fold here')
      else
        vim.cmd('normal! za')
      end
    end, 'Toggle fold')
    map('<leader>z1', function() fold_from(1) end, 'Fold all headings')
    map('<leader>z2', function() fold_from(2) end, 'Fold from level 2')
    map('<leader>z3', function() fold_from(3) end, 'Fold from level 3')
    map('<leader>zu', function() vim.cmd('normal! zR') end, 'Unfold all')
  end,
})

-- 5. PLUGINS ------------------------------------------------------------------

-- Install everything in one go (downloads on first start)
vim.pack.add({
  'https://github.com/ibhagwan/fzf-lua', -- fuzzy finder
  'https://github.com/nvim-mini/mini.files', -- file explorer
  'https://github.com/folke/which-key.nvim', -- key hints popup
  'https://github.com/MeanderingProgrammer/render-markdown.nvim', -- pretty Markdown
  'https://github.com/HakonHarnes/img-clip.nvim', -- paste images
  'https://github.com/mfussenegger/nvim-lint', -- Markdown linting
  'https://github.com/stevearc/conform.nvim', -- Markdown formatting
})

-- Colorscheme (colors/cyberrust.lua in this config folder)
vim.cmd.colorscheme('cyberrust')

-- Key hints: names for the groups of <leader> keys
require('which-key').setup {}
require('which-key').add({
  { '<leader>f', group = 'Find' },
  { '<leader>i', group = 'Images' },
  { '<leader>l', group = 'Spell language' },
  { '<leader>m', group = 'Markdown' },
  { '<leader>u', group = 'Toggles' },
  { '<leader>z', group = 'Folds' },
})

-- Fuzzy finder (needs fzf, ripgrep and fd installed)
require('fzf-lua').setup { fzf_colors = true }

vim.keymap.set('n', '<leader>ff', function() require('fzf-lua').files() end, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fg', function() require('fzf-lua').live_grep() end, { desc = 'Search text in files' })
vim.keymap.set('n', '<leader>fb', function() require('fzf-lua').buffers() end, { desc = 'Open buffers' })
vim.keymap.set('n', '<leader>fr', function() require('fzf-lua').oldfiles() end, { desc = 'Recent files' })
vim.keymap.set('n', '<leader>fh', function() require('fzf-lua').help_tags() end, { desc = 'Search help' })

-- File explorer
require('mini.files').setup {}

-- <leader>e: open at the current file; <leader>E: open at the working folder
vim.keymap.set('n', '<leader>e', function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then
    require('mini.files').open(vim.fn.getcwd())
  else
    require('mini.files').open(path, false)
  end
end, { desc = 'File explorer (current file)' })

vim.keymap.set('n', '<leader>E', function()
  require('mini.files').open(vim.fn.getcwd())
end, { desc = 'File explorer (working folder)' })

-- Pretty Markdown (icons need a Nerd Font in the terminal)
local function icon(code)
  return vim.fn.nr2char(code) .. ' '
end

require('render-markdown').setup {
  file_types = { 'markdown' },
  sign = { enabled = false },
  heading = {
    icons = {
      icon(0xF03A4), icon(0xF03A7), icon(0xF03AA),
      icon(0xF03AD), icon(0xF03B1), icon(0xF03B3),
    },
  },
  checkbox = {
    unchecked = { icon = icon(0xF0131) },
    checked = { icon = icon(0xF0C52) },
  },
}

vim.keymap.set('n', '<leader>um', '<cmd>RenderMarkdown toggle<cr>', { desc = 'Toggle Markdown rendering' })

-- Paste images from the clipboard into an "img" folder next to the note
require('img-clip').setup {
  default = {
    use_absolute_path = false,
    relative_to_current_file = true,
    dir_path = 'img',
    prompt_for_file_name = false,
    file_name = '%y%m%d-%H%M%S',
    drag_and_drop = { verbose = false },
  },
  filetypes = {
    markdown = {
      url_encode_path = true,
      template = '![Image](./$FILE_PATH)',
    },
  },
}

vim.keymap.set('n', '<leader>ip', '<cmd>PasteImage<cr>', { desc = 'Paste image from clipboard' })

-- Markdown linting (needs markdownlint-cli2 installed with npm)
vim.diagnostic.config({ virtual_text = true, severity_sort = true })

require('lint').linters_by_ft = {
  markdown = { 'markdownlint-cli2' },
}

-- Use one PC-wide markdownlint-cli2 config for every Markdown buffer.
local markdownlint = require('lint').linters['markdownlint-cli2']
markdownlint.args = { '--config', vim.fn.expand('~/.markdownlint-cli2.jsonc'), '-' }

vim.api.nvim_create_autocmd({ 'BufReadPost', 'FileType', 'BufWritePost', 'InsertLeave', 'TextChanged' }, {
  desc = 'Lint Markdown files',
  callback = function()
    require('lint').try_lint()
  end,
})

-- Markdown formatting: <leader>mf fixes what the linter reports
require('conform').setup {
  formatters_by_ft = {
    markdown = { 'markdownlint-cli2' },
  },
  formatters = {
    ['markdownlint-cli2'] = {
      prepend_args = { '--config', vim.fn.expand('~/.markdownlint-cli2.jsonc') },
    },
  },
}

vim.keymap.set('n', '<leader>mf', function()
  require('conform').format({ lsp_format = 'never' })
end, { desc = 'Format Markdown (fix lint problems)' })
