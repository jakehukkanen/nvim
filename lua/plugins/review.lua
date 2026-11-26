-- ============================================================================
-- lua/plugins/review.lua — Agentic Code Review: Diffview + Gitsigns + Trouble
-- ============================================================================
-- Keymaps are 100% Vim-safe:
--   * ]c / [c            Next / previous git hunk (respects native Diffview mode)
--   * <leader>hp/hs/hu/hr  Preview / stage / undo-stage / reset hunk
--   * <leader>gd / gm    Diff working tree / Diff against main (or HEAD~1)
--   * <leader>gh / gH    File history / Repo history
--   * <leader>gq         Close Diffview
--   * <leader>gb         Toggle inline git blame
--   * <leader>xx / xX    Workspace / Buffer diagnostics (Trouble)
-- ============================================================================

local ui_state = require("config.ui_state")

local function diff_against_base()
  -- Prefer origin/HEAD -> main -> master -> HEAD~1
  local candidates = { "origin/HEAD", "main", "master", "HEAD~1" }
  for _, ref in ipairs(candidates) do
    vim.fn.system({ "git", "rev-parse", "--verify", "--quiet", ref })
    if vim.v.shell_error == 0 then
      vim.cmd("DiffviewOpen " .. ref .. "...HEAD")
      return
    end
  end
  vim.cmd("DiffviewOpen")
end

return {
  -- Multi-file side-by-side diff viewer (core agentic review tool)
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewRefresh" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Diff working tree (agent review)" },
      { "<leader>gm", diff_against_base, desc = "Diff branch against main / HEAD~1" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Current file git history" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "Repo git history" },
      { "<leader>gq", "<cmd>DiffviewClose<CR>", desc = "Close Diffview" },
    },
    opts = function()
      return {
        use_icons = ui_state.nerd_font(),
        enhanced_diff_hl = true,
        view = {
          default = { layout = "diff2_horizontal" },
          merge_tool = { layout = "diff3_mixed" },
        },
        file_panel = {
          win_config = {
            position = "left",
            width = 34,
          },
        },
      }
    end,
  },

  -- Inline git gutter & hunk actions (keeps Vim's native `do`/`dp` intact)
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add          = { text = "│" },
        change       = { text = "│" },
        delete       = { text = "_" },
        topdelete    = { text = "‾" },
        changedelete = { text = "~" },
        untracked    = { text = "┆" },
      },
      current_line_blame = false,
      on_attach = function(bufnr)
        local gs = package.loaded.gitsigns
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = "Git: " .. desc })
        end

        -- Hunk navigation (falls through cleanly inside Diffview diff windows)
        map("n", "]c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next git hunk")

        map("n", "[c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Previous git hunk")

        -- Hunk review actions under <leader>h
        map("n", "<leader>hp", gs.preview_hunk_inline, "Preview hunk inline")
        map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
        map("v", "<leader>hs", function()
          gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Stage selected hunk")
        map("n", "<leader>hu", gs.undo_stage_hunk, "Undo stage hunk")
        map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
        map("v", "<leader>hr", function()
          gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Reset selected hunk")
        map("n", "<leader>gb", gs.toggle_current_line_blame, "Toggle inline blame")
      end,
    },
  },

  -- Structured diagnostics panel for rapid review triage
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Workspace diagnostics" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer diagnostics" },
    },
    opts = function()
      return {
        use_diagnostic_signs = true,
        icons = ui_state.nerd_font() and nil or {
          indent = {
            fold_open = "v ",
            fold_closed = "> ",
          },
          folder_closed = "[+] ",
          folder_open = "[-] ",
        },
      }
    end,
  },
}
