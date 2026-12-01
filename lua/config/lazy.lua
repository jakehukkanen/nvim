-- ============================================================================
-- lua/config/lazy.lua — Zero-sudo lazy.nvim plugin manager bootstrap
-- ============================================================================

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
    }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

local nf = require("config.ui_state").nerd_font()

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  defaults = {
    lazy = false,
  },
  install = {
    colorscheme = { "ayu-mirage", "habamax" },
  },
  rocks = {
    enabled = false, -- Avoids needing luarocks/system build deps on uni machines
  },
  checker = {
    enabled = false, -- Don't spam network checks on startup
  },
  change_detection = {
    notify = false,
  },
  ui = {
    border = "rounded",
    icons = nf and nil or {
      cmd = "[cmd]",
      config = "[cfg]",
      event = "[evt]",
      ft = "[ft]",
      init = "[init]",
      keys = "[key]",
      plugin = "[plg]",
      runtime = "[rt]",
      require = "[req]",
      source = "[src]",
      start = "[run]",
      task = "[tsk]",
      lazy = "[z] ",
    },
  },
})
