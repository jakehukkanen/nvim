-- ============================================================================
-- lua/plugins/snacks.lua — Zed-style Explorer, Fuzzy Picker, Scratchpads & UI
-- ============================================================================

local ui_state = require("config.ui_state")

local function build_picker_icons()
  local nf = ui_state.nerd_font()
  local ic = ui_state.icons()

  if nf then
    return {
      files = { enabled = true },
      git = { enabled = true },
      diagnostics = {
        Error = ic.diagnostics.error,
        Warn = ic.diagnostics.warn,
        Info = ic.diagnostics.info,
        Hint = ic.diagnostics.hint,
      },
      kinds = ic.kinds,
    }
  end

  -- Clean ASCII fallback for terminals without Nerd Fonts
  return {
    files = {
      enabled = false,
      dir = ic.ui.folder_closed,
      dir_open = ic.ui.folder_open,
      file = ic.ui.file,
    },
    tree = {
      vertical = "| ",
      middle = "|-",
      last = "`-",
    },
    git = {
      enabled = true,
      staged = "+",
      added = "+",
      deleted = "-",
      ignored = "I",
      modified = "~",
      renamed = "R",
      unmerged = "!",
      untracked = "?",
    },
    diagnostics = {
      Error = "E:",
      Warn = "W:",
      Info = "I:",
      Hint = "H:",
    },
    kinds = ic.kinds,
  }
end

-- Live-update picker/explorer icons when toggling Nerd Fonts (<leader>un)
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("UserSnacksIcons", { clear = true }),
  pattern = "NerdFontToggled",
  callback = function()
    local ok, snacks = pcall(require, "snacks")
    if ok and snacks.config and snacks.config.picker then
      snacks.config.picker.icons = vim.tbl_deep_extend("force", snacks.config.picker.icons or {}, build_picker_icons())
    end
  end,
})

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = function()
    local nf = ui_state.nerd_font()
    return {
      bigfile = { enabled = true },
      bufdelete = { enabled = true },
      explorer = {
        enabled = true,
        replace_netrw = true,
      },
      indent = {
        enabled = true,
        animate = { enabled = false },
        indent = { char = nf and "│" or "|" },
        scope = { char = nf and "│" or "|" },
      },
      input = { enabled = true },
      notifier = {
        enabled = true,
        timeout = 3000,
      },
      picker = {
        enabled = true,
        icons = build_picker_icons(),
        sources = {
          files = {
            hidden = true, -- Show dotfiles while still respecting .gitignore & excluding .git
          },
          grep = {
            hidden = true,
          },
          explorer = {
            hidden = true,
            auto_close = false,
            follow_file = true,
            layout = {
              layout = {
                position = "left",
                width = 34,
              },
            },
          },
        },
      },
      quickfile = { enabled = true },
      scratch = {
        enabled = true,
        name = "Scratch",
        ft = function()
          if vim.bo.buftype == "" and vim.bo.filetype ~= "" then
            return vim.bo.filetype
          end
          return "markdown"
        end,
        win = {
          width = 0.78,
          height = 0.78,
          border = "rounded",
        },
      },
      terminal = {
        enabled = true,
        win = {
          position = "bottom",
          height = 0.30,
        },
      },
      words = { enabled = true }, -- Highlights matching LSP symbol references (like Zed)
    }
  end,
  keys = {
    -- Project panel sidebar (like Zed Cmd+B)
    { "<leader>e", function() Snacks.explorer() end, desc = "Toggle project explorer" },

    -- Fuzzy finders (like Zed Cmd+P, Cmd+Shift+F, Cmd+Shift+P)
    { "<leader><space>", function() Snacks.picker.files() end, desc = "Find files" },
    { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
    { "<leader>/", function() Snacks.picker.grep() end, desc = "Live grep in project" },
    { "<leader>fg", function() Snacks.picker.grep() end, desc = "Live grep in project" },
    { "<leader>fw", function() Snacks.picker.grep_word() end, mode = { "n", "x" }, desc = "Grep word / visual selection" },
    { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Switch buffers" },
    { "<leader>,", function() Snacks.picker.buffers() end, desc = "Switch buffers" },
    { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
    { "<leader>fc", function() Snacks.picker.commands() end, desc = "Command palette" },
    { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Search keymaps" },

    -- Git status picker
    { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status (changed files)" },

    -- Persistent scratchpads for assignments & quick experiments
    { "<leader>.", function() Snacks.scratch() end, desc = "Toggle scratchpad" },
    { "<leader>S", function() Snacks.scratch.select() end, desc = "Select scratchpad" },

    -- Shell terminal
    { "<leader>tt", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },
    { "<C-/>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },
  },
}
