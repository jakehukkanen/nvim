-- ============================================================================
-- lua/plugins/ui.lua — Minimal Zed-style Statusline, Buffer Bar & Winbar
-- ============================================================================
-- Automatically switches between Nerd Font glyphs and pure ASCII when you
-- press `<leader>un`.
-- ============================================================================

local ui_state = require("config.ui_state")

local function active_lsp_names()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then
    return ""
  end
  local names = {}
  for _, client in ipairs(clients) do
    table.insert(names, client.name)
  end
  return "LSP:" .. table.concat(names, ",")
end

local function should_show_winbar()
  local normal_wins = 0
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      normal_wins = normal_wins + 1
      if normal_wins > 1 then
        return true
      end
    end
  end

  local rel = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
  return rel:find("[/\\]") ~= nil
end

local function build_lualine_opts()
  local nf = ui_state.nerd_font()
  local ic = ui_state.icons()
  local sep = nf and "│" or "|"

  return {
    options = {
      theme = "auto",
      globalstatus = true,
      icons_enabled = nf,
      component_separators = { left = sep, right = sep },
      section_separators = { left = "", right = "" },
      disabled_filetypes = {
        winbar = { "snacks_picker_list", "snacks_terminal", "agy", "DiffviewFiles", "trouble" },
      },
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = {
        { "branch", icon = ic.git.branch },
        {
          "diff",
          symbols = {
            added = ic.git.added,
            modified = ic.git.modified,
            removed = ic.git.removed,
          },
        },
      },
      lualine_c = {
        {
          "diagnostics",
          symbols = {
            error = ic.diagnostics.error,
            warn = ic.diagnostics.warn,
            info = ic.diagnostics.info,
            hint = ic.diagnostics.hint,
          },
        },
        {
          "filename",
          path = 1,
          symbols = {
            modified = " " .. ic.ui.modified,
            readonly = " " .. ic.ui.readonly,
          },
        },
      },
      lualine_x = {
        { active_lsp_names },
        {
          function()
            return ui_state.copilot() and "ai: on" or "ai: off"
          end,
        },
        {
          function()
            return ui_state.autoformat() and "" or "[fmt:off]"
          end,
        },
        "filetype",
      },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },
    -- Clean Zed-style top buffer bar (works seamlessly with <S-h> / <S-l>)
    tabline = {
      lualine_a = {
        {
          "buffers",
          show_filename_only = true,
          hide_filename_extension = false,
          show_modified_status = true,
          mode = 0,
          symbols = {
            modified = " " .. ic.ui.modified,
            alternate_file = "",
            directory = ic.ui.folder_closed,
          },
        },
      },
      lualine_z = {
        {
          "tabs",
          cond = function()
            return #vim.api.nvim_list_tabpages() > 1
          end,
        },
      },
    },
    -- Subtle Zed-style breadcrumb header (only for nested paths or multiple splits)
    winbar = {
      lualine_c = {
        {
          "filename",
          path = 1,
          cond = should_show_winbar,
          symbols = {
            modified = " " .. ic.ui.modified,
            readonly = " " .. ic.ui.readonly,
          },
        },
      },
    },
    inactive_winbar = {
      lualine_c = {
        {
          "filename",
          path = 1,
          cond = should_show_winbar,
        },
      },
    },
  }
end

return {
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    config = function()
      local lualine = require("lualine")
      lualine.setup(build_lualine_opts())

      -- Live-refresh when toggling Nerd Fonts (<leader>un) or switching themes (<leader>uc)
      local group = vim.api.nvim_create_augroup("UserLualineRefresh", { clear = true })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "NerdFontToggled",
        callback = function()
          lualine.setup(build_lualine_opts())
        end,
      })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = group,
        callback = function()
          lualine.setup(build_lualine_opts())
        end,
      })
    end,
  },
}
