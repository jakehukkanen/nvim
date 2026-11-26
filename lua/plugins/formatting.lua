-- ============================================================================
-- lua/plugins/formatting.lua — Format on save (ON by default, <leader>uf)
-- ============================================================================

local ui_state = require("config.ui_state")

return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        mode = { "n", "v" },
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        desc = "Format buffer / selection",
      },
    },
    opts = {
      formatters_by_ft = {
        python = { "ruff_organize_imports", "ruff_format" },
        rust = { "rustfmt" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        javascript = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        json = { "prettierd", "prettier", stop_after_first = true },
        yaml = { "prettierd", "prettier", stop_after_first = true },
        markdown = { "prettierd", "prettier", stop_after_first = true },
        lua = { "stylua" },
        nix = { "nixfmt" },
      },
      format_on_save = function()
        if not ui_state.autoformat() then
          return nil
        end
        return {
          timeout_ms = 1000,
          lsp_format = "fallback",
        }
      end,
    },
  },
}
