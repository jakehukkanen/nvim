-- ============================================================================
-- lua/config/options.lua — Clean, Zed-like editor defaults
-- ============================================================================

local opt = vim.opt

-- Visuals & layout
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.showmode = false          -- Mode is displayed in the statusline
opt.laststatus = 3            -- Global statusline (like Zed's bottom bar)
opt.showtabline = 2           -- Always show buffer/tab bar (like Zed's top bar)
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.linebreak = true
opt.splitright = true
opt.splitbelow = true
opt.fillchars = { diff = "╱", eob = " " }
opt.winborder = "rounded"
-- Send active colorscheme's `Cursor` highlight to terminals supporting OSC 12 (e.g. Ghostty)
opt.guicursor = "n-v-c-sm:block-Cursor/lCursor,i-ci-ve:ver25-Cursor/lCursor,r-cr-o:hor20-Cursor/lCursor,t:block-blinkon500-blinkoff500-TermCursor"

-- Indentation (4 spaces default; filetype plugins override per language)
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.inccommand = "split"      -- Live preview for :%s substitutions

-- Use ripgrep for built-in :grep / :lgrep when available
if vim.fn.executable("rg") == 1 then
  opt.grepprg = "rg --vimgrep --smart-case --hidden --glob=!.git"
  opt.grepformat = "%f:%l:%c:%m"
end

-- Editing & agentic workflow ergonomics
opt.autoread = true           -- Auto-reload files edited by agents on disk
opt.confirm = true            -- Ask to save unsaved changes instead of failing
opt.undofile = true           -- Persistent undo history across restarts
opt.swapfile = false          -- Avoid noisy .swp collisions with agents
opt.updatetime = 250          -- Snappy CursorHold (checktime, LSP words, gitsigns)
opt.timeoutlen = 350          -- Responsive jk escape & which-key popup
opt.mouse = "a"

-- System clipboard (skip in headless/SSH sessions without a clipboard provider)
if not vim.env.SSH_TTY then
  opt.clipboard = "unnamedplus"
end

-- Folding (Tree-sitter folds open by default; toggle with za/zc/zo)
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Completion popup defaults
opt.completeopt = { "menu", "menuone", "noselect" }
opt.pumheight = 12

-- Apply initial diagnostic styling (respects Nerd Font state)
require("config.ui_state").apply_diagnostics()
