-- ============================================================================
-- lua/plugins/editor.lua — Flash, Surround, Auto-Pairs, Which-Key
-- ============================================================================
-- Keeps all familiar Vim actions intact except `s` for flash.nvim.
-- ============================================================================

local ui_state = require("config.ui_state")

return {
  -- Lightning-fast jump navigation (`s` only; `S` stays standard Vim)
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {
      modes = {
        char = {
          jump_labels = false, -- Keep standard f/t/F/T behavior clean
        },
      },
    },
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash jump",
      },
      {
        "<leader>s",
        mode = { "n", "x", "o" },
        function()
          require("flash").treesitter()
        end,
        desc = "Flash Treesitter select",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
      {
        "R",
        mode = { "o", "x" },
        function()
          require("flash").treesitter_search()
        end,
        desc = "Flash Treesitter search",
      },
    },
  },

  -- Zed-compatible surround motions: ys / ds / cs
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    opts = {},
  },

  -- Lightweight Zed-like bracket/quote auto-pairing
  {
    "nvim-mini/mini.pairs",
    version = "*",
    event = "InsertEnter",
    opts = {},
  },

  -- Discoverable <Space> leader menu
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = function()
      return {
        preset = "modern",
        delay = 300,
        icons = {
          mappings = ui_state.nerd_font(),
          breadcrumb = ">",
          separator = "->",
          group = "+",
        },
        spec = {
          { "<leader>a", group = "Antigravity (agy)" },
          { "<leader>b", group = "Buffers" },
          { "<leader>c", group = "Code / LSP" },
          { "<leader>f", group = "Find / Search" },
          { "<leader>g", group = "Git / Review" },
          { "<leader>h", group = "Git Hunks" },
          { "<leader>t", group = "Terminal" },
          { "<leader>u", group = "UI / Toggles" },
          { "<leader>x", group = "Diagnostics" },
        },
      }
    end,
  },
}
