-- ============================================================================
-- lua/plugins/completion.lua — SuperTab completion via blink.cmp
-- ============================================================================

local ui_state = require("config.ui_state")

return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = "InsertEnter",
    dependencies = {
      "rafamadriz/friendly-snippets",
    },
    opts = function()
      return {
        keymap = {
          preset = "super-tab",
          ["<Tab>"] = {
            function(cmp)
              if cmp.snippet_active() then
                return cmp.accept()
              end
              if cmp.is_menu_visible() then
                return cmp.select_and_accept()
              end
            end,
            function()
              return vim.lsp.inline_completion.get()
            end,
            "snippet_forward",
            "fallback",
          },
        },
        appearance = {
          nerd_font_variant = "mono",
          kind_icons = ui_state.icons().kinds,
        },
        completion = {
          documentation = {
            auto_show = true,
            auto_show_delay_ms = 200,
            window = { border = "rounded" },
          },
          menu = {
            border = "rounded",
          },
          ghost_text = {
            enabled = false,
          },
        },
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },
        -- Uses fast prebuilt Rust binary when supported; falls back cleanly to Lua
        -- on restricted university systems or NixOS without nix-ld
        fuzzy = {
          implementation = "prefer_rust",
        },
      }
    end,
    opts_extend = { "sources.default" },
  },
}
