-- ============================================================================
-- lua/plugins/colorschemes.lua — Curated themes + <leader>uc switcher
-- ============================================================================
-- Included themes:
--   1. Ayu Mirage         (default — Shatur/neovim-ayu)
--   2. One Dark Pro       (olimorris/onedarkpro.nvim)
--   3. Kanagawa Dragon    (rebelot/kanagawa.nvim)
-- ============================================================================

local ui_state = require("config.ui_state")

local THEMES = {
  { id = "ayu-mirage",      label = "Ayu Mirage (Default)" },
  { id = "onedark",         label = "One Dark Pro" },
  { id = "kanagawa-dragon", label = "Kanagawa Dragon" },
}

local function apply_theme(id, save)
  local ok, err = pcall(vim.cmd.colorscheme, id)
  if not ok then
    vim.notify("Could not load colorscheme '" .. id .. "': " .. tostring(err), vim.log.levels.WARN)
    pcall(vim.cmd.colorscheme, "habamax")
    return
  end

  if save then
    ui_state.set_colorscheme(id)
  end
end

local function pick_theme()
  vim.ui.select(THEMES, {
    prompt = "Select Colorscheme",
    format_item = function(item)
      local active = (ui_state.colorscheme() == item.id) and " [active]" or ""
      return item.label .. active
    end,
  }, function(choice)
    if choice then
      apply_theme(choice.id, true)
    end
  end)
end

vim.keymap.set("n", "<leader>uc", pick_theme, { desc = "Switch colorscheme" })

return {
  {
    "Shatur/neovim-ayu",
    priority = 1000,
    lazy = false,
    config = function()
      require("ayu").setup({
        mirage = true,
        terminal = true,
        overrides = {},
      })
      apply_theme(ui_state.colorscheme(), false)
    end,
  },
  {
    "olimorris/onedarkpro.nvim",
    priority = 900,
    lazy = false,
    opts = {
      options = {
        cursorline = true,
        terminal_colors = true,
      },
    },
  },
  {
    "rebelot/kanagawa.nvim",
    priority = 900,
    lazy = false,
    opts = {
      compile = false,
      commentStyle = { italic = true },
      keywordStyle = { italic = true },
      theme = "dragon",
    },
  },
}
