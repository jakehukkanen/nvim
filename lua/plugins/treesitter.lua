-- ============================================================================
-- lua/plugins/treesitter.lua — Syntax highlighting, folding & Zed textobjects
-- ============================================================================
-- Uses nvim-treesitter's `main` branch + Neovim 0.12's native vim.treesitter.
-- ============================================================================

local PARSERS = {
  "python",
  "rust",
  "bash",
  "c",
  "cpp",
  "typescript",
  "tsx",
  "javascript",
  "lua",
  "nix",
  "markdown",
  "markdown_inline",
  "json",
  "toml",
  "yaml",
  "diff",
  "gitcommit",
  "vim",
  "vimdoc",
  "query",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      -- Only auto-install parsers when the tree-sitter CLI is present
      if vim.fn.executable("tree-sitter") == 1 then
        pcall(ts.install, PARSERS)
      end

      -- Enable native Neovim Treesitter highlighting & folding whenever a parser exists
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(ev)
          local ok = pcall(vim.treesitter.start, ev.buf)
          if ok and ev.buf == vim.api.nvim_get_current_buf() then
            vim.wo[0].foldmethod = "expr"
            vim.wo[0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    dependencies = {
      { "nvim-treesitter/nvim-treesitter", branch = "main" },
    },
    init = function()
      vim.g.no_plugin_maps = true
    end,
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = {
          enable = true,
          lookahead = true,
        },
        move = {
          enable = true,
          set_jumps = true,
        },
      })

      local select_obj = require("nvim-treesitter-textobjects.select").select_textobject
      local move = require("nvim-treesitter-textobjects.move")

      -- Zed-parity Treesitter textobjects (Visual & Operator-pending only)
      local textobjects = {
        { "af", "@function.outer", "Around function" },
        { "if", "@function.inner", "Inside function" },
        { "ac", "@class.outer", "Around class" },
        { "ic", "@class.inner", "Inside class" },
        { "aa", "@parameter.outer", "Around argument" },
        { "ia", "@parameter.inner", "Inside argument" },
      }
      for _, item in ipairs(textobjects) do
        vim.keymap.set({ "x", "o" }, item[1], function()
          select_obj(item[2], "textobjects")
        end, { desc = item[3] })
      end

      -- Zed-parity method jumps: ]m / [m
      vim.keymap.set({ "n", "x", "o" }, "]m", function()
        move.goto_next_start("@function.outer", "textobjects")
      end, { desc = "Next function/method" })

      vim.keymap.set({ "n", "x", "o" }, "[m", function()
        move.goto_previous_start("@function.outer", "textobjects")
      end, { desc = "Previous function/method" })
    end,
  },
}
