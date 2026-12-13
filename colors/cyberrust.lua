-- CyberObs colorscheme for Neovim
--
-- Colors are taken from the Cybertron 2.3.0 Obsidian theme (theme.css by nickmilo).
-- Install: save this file as  <nvim config folder>/colors/cybervim.lua
-- Use it:  :colorscheme cybervim   (or vim.cmd.colorscheme('cybervim') in init.lua)

vim.cmd('highlight clear')
if vim.fn.exists('syntax_on') == 1 then
  vim.cmd('syntax reset')
end
vim.o.termguicolors = true
vim.o.background = 'dark'
vim.g.colors_name = 'cybertron'

-- PALETTE ------------------------------------------------------------------

local c = {
  -- backgrounds (Obsidian: primary, primary-alt, secondary-alt, secondary)
  bg = '#141414', -- Obsidian's sidebar black (its editor is lighter: #2f3136)
  bg_alt = '#222222', -- cursor line, folds
  bg_dark = '#1b1b1b', -- floating windows, code blocks
  bg_darker = '#0c0c0c', -- statusline
  code_bg = '#2b2d33', -- inline code

  -- text
  text = '#5dbcd2', -- Obsidian's normal text is cyan
  text_muted = '#aaaaaa',
  text_faint = '#999999',
  code_text = '#d4d4d4',

  -- UI
  border = '#595959',
  selection = '#164f92',

  -- accents
  accent = '#319cb4',
  cyan = '#52c1da',
  purple = '#9e8aff', -- bold text
  lavender = '#b9adff',
  heading_blue = '#7aa2f7',
  quote = '#8272d0', -- blockquote border
  yellow = '#fcf601', -- list bullets, tags
  list_marker = '#b4b4b4', -- grey ordered and unordered list markers
  h1_yellow = '#c7c400',
  h3_rust = '#d9603b',
  bold_amber = '#ffb454',
  highlight_bg = '#e6d36a',
  highlight_text = '#1b1b1b',
  green = '#67c073',
  olive = '#bac04f', -- italic text
  pink = '#d669bc', -- links
  pink_hot = '#f469bc', -- errors
  pink_soft = '#de87ca',
  pink_light = '#ec9ad9',
  orange = '#fe8019',
  grey = '#b4b4b4',
}

-- Heading colors h1..h6, same as Obsidian
local heading = { c.h1_yellow, c.green, c.h3_rust, c.heading_blue, c.pink_soft, c.grey }

-- Mix color `fg` over `bg` with opacity `a` (0..1), returns a hex string
local function blend(fg, bg, a)
  local function rgb(hex)
    hex = hex:gsub('#', '')
    return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
  end
  local fr, fgc, fb = rgb(fg)
  local br, bgc, bb = rgb(bg)
  local function mix(f, b)
    return math.floor(f * a + b * (1 - a) + 0.5)
  end
  return string.format('#%02x%02x%02x', mix(fr, br), mix(fgc, bgc), mix(fb, bb))
end

local hl = function(name, val)
  vim.api.nvim_set_hl(0, name, val)
end

-- Some Markdown parsers do not expose ==highlight== as a Tree-sitter capture.
-- Highlight the enclosed text through Vim's Markdown syntax as a fallback.
vim.api.nvim_create_augroup('CyberObsMarkdownHighlight', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
  group = 'CyberObsMarkdownHighlight',
  pattern = 'markdown',
  callback = function()
    vim.cmd([[syntax match CyberObsHighlight /==\zs.\{-}\ze==/]])
  end,
})

-- EDITOR UI ----------------------------------------------------------------

local ui = {
  Normal = { fg = c.text, bg = c.bg },
  NormalNC = { fg = c.text, bg = c.bg },
  NormalFloat = { fg = c.text, bg = c.bg_dark },
  FloatBorder = { fg = c.border, bg = c.bg_dark },
  FloatTitle = { fg = c.yellow, bg = c.bg_dark, bold = true },
  Cursor = { fg = c.bg, bg = c.text },
  CursorLine = { bg = c.bg_alt },
  CursorColumn = { bg = c.bg_alt },
  ColorColumn = { bg = c.bg_alt },
  LineNr = { fg = c.border },
  CursorLineNr = { fg = c.yellow, bold = true },
  SignColumn = { fg = c.text_faint, bg = c.bg },
  FoldColumn = { fg = c.text_faint, bg = c.bg },
  Folded = { fg = c.text_muted, bg = c.bg_alt },
  EndOfBuffer = { fg = c.bg },
  NonText = { fg = blend(c.text, c.bg, 0.25) },
  Whitespace = { fg = blend(c.text, c.bg, 0.25) },
  SpecialKey = { fg = blend(c.text, c.bg, 0.25) },
  Conceal = { fg = c.text_faint },
  Visual = { bg = c.selection },
  VisualNOS = { bg = c.selection },
  Search = { fg = '#ffffff', bg = blend(c.yellow, c.bg, 0.4) }, -- Obsidian's highlight color
  CurSearch = { fg = c.bg, bg = c.orange, bold = true },
  IncSearch = { fg = c.bg, bg = c.orange },
  Substitute = { fg = c.bg, bg = c.pink_hot },
  MatchParen = { bg = c.border, bold = true },
  WinSeparator = { fg = c.border },
  VertSplit = { fg = c.border },
  StatusLine = { fg = c.text, bg = c.bg_darker },
  StatusLineNC = { fg = c.text_faint, bg = c.bg_darker },
  TabLine = { fg = c.text_faint, bg = c.bg_darker },
  TabLineSel = { fg = c.text, bg = c.bg, bold = true },
  TabLineFill = { bg = c.bg_darker },
  WinBar = { fg = c.text, bg = c.bg },
  WinBarNC = { fg = c.text_faint, bg = c.bg },
  Pmenu = { fg = c.text, bg = c.bg_dark },
  PmenuSel = { fg = '#ffffff', bg = c.selection },
  PmenuSbar = { bg = c.bg_alt },
  PmenuThumb = { bg = c.border },
  WildMenu = { fg = '#ffffff', bg = c.selection },
  Directory = { fg = c.cyan },
  Title = { fg = c.h1_yellow, bold = true },
  CyberRustDashboardCyber = { fg = c.cyan, bold = true },
  CyberRustDashboardRust = { fg = c.h3_rust, bold = true },
  ErrorMsg = { fg = c.pink_hot, bold = true },
  WarningMsg = { fg = c.orange },
  ModeMsg = { fg = c.text, bold = true },
  MoreMsg = { fg = c.green },
  Question = { fg = c.green },
  QuickFixLine = { bg = c.selection },

  -- Spelling
  SpellBad = { undercurl = true, sp = c.pink_hot },
  SpellCap = { undercurl = true, sp = c.orange },
  SpellRare = { undercurl = true, sp = c.purple },
  SpellLocal = { undercurl = true, sp = c.cyan },

  -- Diagnostics
  DiagnosticError = { fg = c.pink_hot },
  DiagnosticWarn = { fg = c.orange },
  DiagnosticInfo = { fg = c.cyan },
  DiagnosticHint = { fg = c.green },
  DiagnosticOk = { fg = c.green },
  DiagnosticVirtualTextError = { fg = c.pink_hot, bg = blend(c.pink_hot, c.bg, 0.12) },
  DiagnosticVirtualTextWarn = { fg = c.orange, bg = blend(c.orange, c.bg, 0.12) },
  DiagnosticVirtualTextInfo = { fg = c.cyan, bg = blend(c.cyan, c.bg, 0.12) },
  DiagnosticVirtualTextHint = { fg = c.green, bg = blend(c.green, c.bg, 0.12) },
  DiagnosticUnderlineError = { undercurl = true, sp = c.pink_hot },
  DiagnosticUnderlineWarn = { undercurl = true, sp = c.orange },
  DiagnosticUnderlineInfo = { undercurl = true, sp = c.cyan },
  DiagnosticUnderlineHint = { undercurl = true, sp = c.green },

  -- Diff
  DiffAdd = { bg = blend(c.green, c.bg, 0.2) },
  DiffChange = { bg = blend(c.cyan, c.bg, 0.15) },
  DiffDelete = { bg = blend(c.pink_hot, c.bg, 0.2) },
  DiffText = { bg = blend(c.cyan, c.bg, 0.35) },
  Added = { fg = c.green },
  Changed = { fg = c.cyan },
  Removed = { fg = c.pink_hot },
}

-- CODE SYNTAX (for code blocks and other filetypes) --------------------------

local syntax = {
  Comment = { fg = c.text_faint, italic = true },
  Constant = { fg = c.pink_soft },
  String = { fg = c.green },
  Character = { fg = c.green },
  Number = { fg = c.orange },
  Boolean = { fg = c.orange },
  Float = { fg = c.orange },
  Identifier = { fg = c.text },
  Function = { fg = c.cyan },
  Statement = { fg = c.purple },
  Conditional = { fg = c.purple },
  Repeat = { fg = c.purple },
  Label = { fg = c.purple },
  Operator = { fg = c.accent },
  Keyword = { fg = c.purple },
  Exception = { fg = c.purple },
  PreProc = { fg = c.lavender },
  Include = { fg = c.lavender },
  Define = { fg = c.lavender },
  Macro = { fg = c.lavender },
  Type = { fg = c.h1_yellow },
  StorageClass = { fg = c.purple },
  Structure = { fg = c.h1_yellow },
  Special = { fg = c.pink },
  SpecialChar = { fg = c.pink },
  Delimiter = { fg = c.accent },
  Tag = { fg = c.accent },
  Underlined = { underline = true },
  Error = { fg = c.pink_hot },
  Todo = { fg = c.bg, bg = c.yellow, bold = true },
}

-- MARKDOWN (the part that matches Obsidian) -----------------------------------

local markdown = {
  ['@markup.strong'] = { fg = c.bold_amber, bold = true }, -- **bold**
  ['@markup.highlight'] = { fg = c.highlight_text, bg = c.highlight_bg }, -- ==highlight==
  ['@markup.highlight.markdown'] = { fg = c.highlight_text, bg = c.highlight_bg },
  CyberObsHighlight = { fg = c.highlight_text, bg = c.highlight_bg },
  ['@markup.italic'] = { fg = c.olive, italic = true }, -- *italic*
  ['@markup.strikethrough'] = { fg = c.text_faint, strikethrough = true },
  ['@markup.underline'] = { underline = true },
  ['@markup.link'] = { fg = c.pink }, -- [label](url)
  ['@markup.link.label'] = { fg = c.pink },
  ['@markup.link.url'] = { fg = c.accent, underline = true },
  ['@string.special.url'] = { fg = c.accent, underline = true },
  ['@markup.raw'] = { fg = c.code_text, bg = c.code_bg }, -- `inline code`
  ['@markup.raw.block'] = { fg = c.code_text },
  ['@markup.raw.delimiter.markdown'] = { fg = c.accent }, -- ``` fences
  ['@label.markdown'] = { fg = c.accent }, -- language name after the fence
  ['@markup.quote'] = { fg = c.text, italic = false }, -- > quote text
  ['@punctuation.special.markdown'] = { fg = c.quote, bold = true }, -- > marker
  ['@markup.list'] = { fg = c.list_marker, bold = true }, -- list markers
  ['@markup.list.checked'] = { fg = c.green },
  ['@markup.list.unchecked'] = { fg = c.text_faint },
  ['@punctuation.delimiter.markdown'] = { fg = c.accent },
}

for i = 1, 6 do
  local col = heading[i]
  markdown['@markup.heading.' .. i] = { fg = col, bold = true }
  markdown['@markup.heading.' .. i .. '.markdown'] = { fg = col, bold = true }
  markdown['@markup.heading.' .. i .. '.marker'] = { fg = col, bold = true }
  markdown['@markup.heading.' .. i .. '.marker.markdown'] = { fg = col, bold = true }
  -- render-markdown.nvim headings
  markdown['RenderMarkdownH' .. i] = { fg = col, bold = true }
  markdown['RenderMarkdownH' .. i .. 'Bg'] = { fg = col, bg = blend(col, c.bg, 0.18), bold = true }
  markdown['RenderMarkdownQuote' .. i] = { fg = c.quote }
end

local render_markdown = {
  RenderMarkdownCode = { bg = c.bg_dark },
  RenderMarkdownCodeInline = { fg = c.code_text, bg = c.code_bg },
  RenderMarkdownInlineHighlight = { fg = c.highlight_text, bg = c.highlight_bg },
  RenderMarkdownCodeBorder = { bg = c.bg_dark },
  RenderMarkdownBullet = { fg = c.list_marker, bold = true },
  RenderMarkdownQuote = { fg = c.quote },
  RenderMarkdownLink = { fg = c.pink },
  RenderMarkdownWikiLink = { fg = c.pink },
  RenderMarkdownUnchecked = { fg = c.text_faint },
  RenderMarkdownChecked = { fg = c.green },
  RenderMarkdownTodo = { fg = c.orange },
  RenderMarkdownDash = { fg = c.text },
  RenderMarkdownSign = { fg = c.text_faint },
  RenderMarkdownTableHead = { fg = c.cyan, bold = true },
  RenderMarkdownTableRow = { fg = c.text },
  RenderMarkdownTableFill = { fg = c.border },
}

-- PLUGINS ------------------------------------------------------------------

local plugins = {
  -- mini.files
  MiniFilesNormal = { fg = c.text, bg = c.bg_dark },
  MiniFilesBorder = { fg = c.border, bg = c.bg_dark },
  MiniFilesBorderModified = { fg = c.orange, bg = c.bg_dark },
  MiniFilesTitle = { fg = c.text_faint, bg = c.bg_dark },
  MiniFilesTitleFocused = { fg = c.yellow, bg = c.bg_dark, bold = true },
  MiniFilesDirectory = { fg = c.cyan },
  MiniFilesFile = { fg = c.text },
  MiniFilesCursorLine = { bg = c.selection },

  -- mini.statusline
  MiniStatuslineModeNormal = { fg = c.bg, bg = c.cyan, bold = true },
  MiniStatuslineModeInsert = { fg = c.bg, bg = c.green, bold = true },
  MiniStatuslineModeVisual = { fg = c.bg, bg = c.purple, bold = true },
  MiniStatuslineModeReplace = { fg = c.bg, bg = c.pink_hot, bold = true },
  MiniStatuslineModeCommand = { fg = c.bg, bg = c.orange, bold = true },
  MiniStatuslineModeOther = { fg = c.bg, bg = c.h1_yellow, bold = true },
  MiniStatuslineDevinfo = { fg = c.text_muted, bg = c.bg_dark },
  MiniStatuslineFileinfo = { fg = c.text_muted, bg = c.bg_dark },
  MiniStatuslineFilename = { fg = c.text, bg = c.bg_darker },
  MiniStatuslineInactive = { fg = c.text_faint, bg = c.bg_darker },

  -- which-key
  WhichKey = { fg = c.cyan },
  WhichKeyGroup = { fg = c.purple },
  WhichKeyDesc = { fg = c.text },
  WhichKeySeparator = { fg = c.border },
  WhichKeyNormal = { bg = c.bg_dark },
  WhichKeyBorder = { fg = c.border, bg = c.bg_dark },

  -- fzf-lua
  FzfLuaNormal = { fg = c.text, bg = c.bg_dark },
  FzfLuaBorder = { fg = c.border, bg = c.bg_dark },
  FzfLuaTitle = { fg = c.yellow, bg = c.bg_dark, bold = true },
  FzfLuaCursorLine = { bg = c.selection },
  FzfLuaHeaderText = { fg = c.orange },
  FzfLuaFzfMatch = { fg = c.yellow, bold = true },
}

-- APPLY --------------------------------------------------------------------

for _, group in ipairs({ ui, syntax, markdown, render_markdown, plugins }) do
  for name, val in pairs(group) do
    hl(name, val)
  end
end

-- CYBERRUST STARTUP SCREEN --------------------------------------------------
-- Show the logo only when Neovim starts without a file.
local cyberrust_logo = {
  '  ______             __                            _______                         __     ',
  ' /      \\           /  |                          /       \\                       /  |    ',
  '/$$$$$$  | __    __ $$ |____    ______    ______  $$$$$$$  | __    __   _______  _$$ |_   ',
  '$$ |  $$/ /  |  /  |$$      \\  /      \\  /      \\ $$ |__$$ |/  |  /  | /       |/ $$   |  ',
  '$$ |      $$ |  $$ |$$$$$$$  |/$$$$$$  |/$$$$$$  |$$    $$< $$ |  $$ |/$$$$$$$/ $$$$$$/   ',
  '$$ |   __ $$ |  $$ |$$ |  $$ |$$    $$ |$$ |  $$/ $$$$$$$  |$$ |  $$ |$$      \\   $$ | __ ',
  '$$ \\__/  |$$ \\__$$ |$$ |__$$ |$$$$$$$$/ $$ |      $$ |  $$ |$$ \\__$$ | $$$$$$  |  $$ |/  |',
  '$$    $$/ $$    $$ |$$    $$/ $$       |$$ |      $$ |  $$ |$$    $$/ /     $$/   $$  $$/ ',
  ' $$$$$$/   $$$$$$$ |$$$$$$$/   $$$$$$$/ $$/       $$/   $$/  $$$$$$/  $$$$$$$/     $$$$/  ',
  '          /  \\__$$ |',
  '          $$    $$/ ',
  '           $$$$$$/  ',
}
local cyberobs_dashboard_ns = vim.api.nvim_create_namespace('CyberObsDashboard')

local function draw_cyberobs_dashboard(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    return
  end
  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)
  local logo_width = 0
  for _, line in ipairs(cyberrust_logo) do
    logo_width = math.max(logo_width, vim.fn.strdisplaywidth(line))
  end
  local left = math.max(0, math.floor((width - logo_width) / 2))
  local top = math.max(0, math.floor((height - #cyberrust_logo) / 2))
  local lines = {}
  for _ = 1, top do
    table.insert(lines, '')
  end
  for _, line in ipairs(cyberrust_logo) do
    table.insert(lines, string.rep(' ', left) .. line)
  end
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, cyberobs_dashboard_ns, 0, -1)
local cyber_width = 50 -- first word's width in the supplied Big Money lettering
  for i, line in ipairs(cyberrust_logo) do
    local row = top + i - 1
    local split_byte = vim.fn.byteidx(line, cyber_width)
    if split_byte == -1 then
      vim.api.nvim_buf_add_highlight(buf, cyberobs_dashboard_ns, 'CyberRustDashboardCyber', row, 0, -1)
    else
      local split = left + split_byte
      vim.api.nvim_buf_add_highlight(buf, cyberobs_dashboard_ns, 'CyberRustDashboardCyber', row, 0, split)
      vim.api.nvim_buf_add_highlight(buf, cyberobs_dashboard_ns, 'CyberRustDashboardRust', row, split, -1)
    end
  end
end

local dashboard_group = vim.api.nvim_create_augroup('CyberObsDashboard', { clear = true })
vim.api.nvim_create_autocmd('VimEnter', {
  group = dashboard_group,
  desc = 'Show CyberRust logo when Neovim starts without a file',
  callback = function()
    if vim.fn.argc() ~= 0 then
      return
    end
    local buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].buftype = 'nofile'
    vim.bo[buf].bufhidden = 'wipe'
    vim.bo[buf].swapfile = false
    vim.bo[buf].filetype = 'dashboard'
    draw_cyberobs_dashboard(buf)
  end,
})
vim.api.nvim_create_autocmd('VimResized', {
  group = dashboard_group,
  desc = 'Keep CyberRust logo centered after resizing',
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    if vim.bo[buf].filetype == 'dashboard' then
      draw_cyberobs_dashboard(buf)
    end
  end,
})
-- Colors for :terminal
local term = {
  c.bg_darker, c.pink_hot, c.green, c.h1_yellow,
  c.purple, c.pink, c.cyan, c.text_muted,
  c.border, c.pink_light, c.green, c.yellow,
  c.lavender, c.pink_soft, c.cyan, '#ffffff',
}
for i, color in ipairs(term) do
  vim.g['terminal_color_' .. (i - 1)] = color
end
