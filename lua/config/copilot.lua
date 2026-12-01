-- ============================================================================
-- lua/config/copilot.lua — Native GitHub Copilot Inline Completions + Toggle
-- ============================================================================
-- Uses Neovim 0.12's built-in `vim.lsp.inline_completion` + nvim-lspconfig's
-- `copilot` config (GitHub's official `copilot-language-server`).
--
-- Keymaps:
--   <leader>ua  Toggle Copilot ON / OFF (persisted; stops server when OFF)
--   <Tab>       Accept ghost text (via blink.cmp when menu is closed)
--   <M-]> / [   Cycle next / previous suggestion in Insert mode
-- Commands:
--   :LspCopilotSignIn / :LspCopilotSignOut
-- ============================================================================

local M = {}

local ui_state = require("config.ui_state")

local function is_secret(bufnr)
  local name = vim.fs.basename(vim.api.nvim_buf_get_name(bufnr))
  if name == "" then
    return false
  end
  return name:match("^%.env") ~= nil
    or name:match("%.pem$") ~= nil
    or name:match("%.key$") ~= nil
end

local function is_pure_nixos()
  local is_nixos = vim.fn.filereadable("/etc/NIXOS") == 1
  local has_nix_ld = (vim.env.NIX_LD ~= nil and vim.env.NIX_LD ~= "")
  return is_nixos and not has_nix_ld
end

local function ensure_lspconfig_loaded()
  if not package.loaded["lspconfig"] then
    local ok_lazy, lazy = pcall(require, "lazy")
    if ok_lazy then
      pcall(lazy.load, { plugins = { "nvim-lspconfig", "mason.nvim" } })
    end
  end
end

local function ensure_installed(cb, on_fail)
  ensure_lspconfig_loaded()

  -- Already on PATH (e.g. NixOS, global npm, or Mason bin dir)
  if vim.fn.executable("copilot-language-server") == 1 then
    cb()
    return
  end

  if is_pure_nixos() then
    vim.notify(
      "Copilot: `copilot-language-server` not found on PATH.\nAdd it to your NixOS packages (requires allowUnfree = true).",
      vim.log.levels.WARN,
      { title = "Copilot" }
    )
    if on_fail then on_fail() end
    return
  end

  local ok_reg, registry = pcall(require, "mason-registry")
  if not ok_reg then
    vim.notify("Mason registry not available; cannot install copilot-language-server.", vim.log.levels.ERROR, { title = "Copilot" })
    if on_fail then on_fail() end
    return
  end

  local function install_pkg()
    local ok_pkg, pkg = pcall(registry.get_package, "copilot-language-server")
    if not ok_pkg then
      vim.notify("Package `copilot-language-server` not found in Mason registry.", vim.log.levels.ERROR, { title = "Copilot" })
      if on_fail then on_fail() end
      return
    end

    if pkg:is_installed() then
      cb()
      return
    end

    if vim.fn.executable("node") == 0 then
      vim.notify(
        "Copilot requires `node` (>= 20) on PATH to install/run `copilot-language-server`.",
        vim.log.levels.WARN,
        { title = "Copilot" }
      )
      if on_fail then on_fail() end
      return
    end

    vim.notify("Installing `copilot-language-server` via Mason...", vim.log.levels.INFO, { title = "Copilot" })
    pkg:once("install:success", vim.schedule_wrap(function()
      vim.notify("Installed `copilot-language-server`. Run `:LspCopilotSignIn` if not yet signed in.", vim.log.levels.INFO, { title = "Copilot" })
      cb()
    end))
    pkg:once("install:failed", vim.schedule_wrap(function()
      vim.notify("Failed to install `copilot-language-server`. Check `:MasonLog`.", vim.log.levels.ERROR, { title = "Copilot" })
      if on_fail then on_fail() end
    end))
    pkg:install()
  end

  if registry.refresh then
    registry.refresh(vim.schedule_wrap(install_pkg))
  else
    install_pkg()
  end
end

function M.apply(enabled)
  if enabled then
    ensure_installed(function()
      vim.lsp.enable("copilot", true)
      vim.lsp.inline_completion.enable(true)
    end, function()
      ui_state.set_copilot(false)
    end)
  else
    vim.lsp.inline_completion.enable(false)
    if package.loaded["lspconfig"] or vim.lsp.config["copilot"] ~= nil then
      pcall(vim.lsp.enable, "copilot", false)
    end
  end
end

function M.toggle()
  local on = not ui_state.copilot()
  ui_state.set_copilot(on)
  M.apply(on)
  vim.notify("Copilot: " .. (on and "ON" or "OFF"), vim.log.levels.INFO, { title = "Copilot" })
end

function M.setup()

  -- Skip secret files (.env*, *.pem, *.key); otherwise attach anywhere
  vim.lsp.config("copilot", {
    root_dir = function(bufnr, on_dir)
      if not is_secret(bufnr) then
        on_dir(vim.fs.root(bufnr, ".git") or vim.fn.getcwd())
      end
    end,
  })

  -- Zed-style inline completion cycling in Insert mode
  vim.keymap.set("i", "<M-]>", function()
    vim.lsp.inline_completion.select({ count = 1 })
  end, { desc = "Copilot: next suggestion" })

  vim.keymap.set("i", "<M-[>", function()
    vim.lsp.inline_completion.select({ count = -1 })
  end, { desc = "Copilot: previous suggestion" })

  vim.keymap.set("n", "<leader>ua", M.toggle, { desc = "Toggle Copilot completions" })

  if ui_state.copilot() then
    M.apply(true)
  else
    vim.lsp.inline_completion.enable(false)
  end
end

return M
