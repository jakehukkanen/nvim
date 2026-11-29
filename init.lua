-- ============================================================================
-- init.lua — Entrypoint
-- ============================================================================
-- Keep this file tiny and readable:
--   1. Set <Space> as leader & localleader BEFORE plugins load.
--   2. Load core configuration modules under lua/config/.
--   3. Bootstrap lazy.nvim to load modular plugin specs under lua/plugins/.
-- ============================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.ui_state").load()
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.agy").setup()
require("config.lazy")
require("config.copilot").setup()
