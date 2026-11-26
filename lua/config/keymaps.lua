-- ============================================================================
-- lua/config/keymaps.lua — Core & Zed-parity keymaps (Vim-safe)
-- ============================================================================
-- Guiding rule:
--   Nothing besides `s` (flash.nvim) and `<S-h>`/`<S-l>` (buffer cycle)
--   gets in front of familiar Vim actions. Everything else lives under
--   `<leader>` (Space) or safe Zed `g`/`[`/`]` shortcuts.
-- ============================================================================

local map = vim.keymap.set
local ui_state = require("config.ui_state")

-- Insert mode escape: jk -> <Esc>
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- Clear search highlights with <Esc> in Normal mode
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Window / split navigation (works in both Normal and Terminal/agy modes)
map("n", "<C-h>", "<C-w>h", { desc = "Go to left split" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower split" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper split" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right split" })

map("t", "<C-h>", [[<C-\><C-n><C-w>h]], { desc = "Go to left split" })
map("t", "<C-j>", [[<C-\><C-n><C-w>j]], { desc = "Go to lower split" })
map("t", "<C-k>", [[<C-\><C-n><C-w>k]], { desc = "Go to upper split" })
map("t", "<C-l>", [[<C-\><C-n><C-w>l]], { desc = "Go to right split" })
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Resize splits with arrow keys
map("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Increase split height" })
map("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Decrease split height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Decrease split width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Increase split width" })

-- Buffer navigation (Zed's gt / gT remain untouched for Vim tabpages)
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>bd", function()
  if package.loaded["snacks"] then
    require("snacks").bufdelete()
  else
    vim.cmd("bdelete")
  end
end, { desc = "Close buffer (keep layout)" })

-- Keep cursor centered during vertical jumps & search navigation
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next search match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev search match (centered)" })

-- Stay in visual mode when indenting blocks
map("v", "<", "<gv", { desc = "Indent left and reselect" })
map("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Zed incremental syntax selection: [x expand / ]x shrink
-- Powered by Neovim 0.12's native Treesitter selection (`an` / `in`)
map("n", "[x", "van", { remap = true, desc = "Expand syntax selection (Zed)" })
map("x", "[x", "an", { remap = true, desc = "Expand syntax selection (Zed)" })
map("x", "]x", "in", { remap = true, desc = "Shrink syntax selection (Zed)" })

-- Manual disk reload (helpful alongside automatic checktime during agent edits)
map("n", "<leader>gr", "<cmd>checktime<CR>", { desc = "Reload files from disk" })

-- Line diagnostic float (keeps `gh` untouched as Vim Select mode)
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show line diagnostics" })

-- UI & behavior toggles (<leader>u...)
map("n", "<leader>un", function()
  ui_state.toggle_nerd_font()
end, { desc = "Toggle Nerd Font icons (ASCII mode)" })

map("n", "<leader>uf", function()
  ui_state.toggle_autoformat()
end, { desc = "Toggle format on save" })

map("n", "<leader>uw", function()
  vim.wo.wrap = not vim.wo.wrap
  vim.notify("Line wrap: " .. (vim.wo.wrap and "ON" or "OFF"), vim.log.levels.INFO)
end, { desc = "Toggle line wrap" })

map("n", "<leader>ud", function()
  local cfg = vim.diagnostic.config()
  local enabled = cfg.virtual_text ~= false
  vim.diagnostic.config({
    virtual_text = enabled and false or {
      spacing = 2,
      source = "if_many",
      prefix = ui_state.nerd_font() and "●" or "*",
    },
  })
  vim.notify("Diagnostic virtual text: " .. (enabled and "OFF" or "ON"), vim.log.levels.INFO)
end, { desc = "Toggle diagnostic virtual text" })

map("n", "<leader>uh", function()
  local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
  vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
  vim.notify("Inlay hints: " .. (not enabled and "ON" or "OFF"), vim.log.levels.INFO)
end, { desc = "Toggle LSP inlay hints" })
