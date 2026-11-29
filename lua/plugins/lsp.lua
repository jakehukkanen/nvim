-- ============================================================================
-- lua/plugins/lsp.lua — Neovim 0.12 Native LSP + NixOS-Aware Mason
-- ============================================================================
-- How portability works:
--   * macOS & University Linux (no sudo): Mason installs missing LSP binaries
--     into ~/.local/share/nvim/mason/ automatically.
--   * NixOS (pure Nix): Detects /etc/NIXOS without NIX_LD, skips Mason's
--     dynamically linked downloads, and uses LSPs from PATH (nix/packages.nix).
--   * NixOS with programs.nix-ld.enable = true: Mason works out of the box too.
-- ============================================================================

local SERVERS = {
  -- Daily languages
  basedpyright = {
    bin = "basedpyright-langserver",
    config = {
      settings = {
        basedpyright = {
          analysis = {
            typeCheckingMode = "standard",
            autoSearchPaths = true,
            useLibraryCodeForTypes = true,
          },
        },
      },
    },
  },
  ruff = {
    bin = "ruff",
    config = {},
  },
  rust_analyzer = {
    bin = "rust-analyzer",
    config = {
      settings = {
        ["rust-analyzer"] = {
          cargo = { allFeatures = true },
          check = { command = "clippy" },
        },
      },
    },
  },
  bashls = {
    bin = "bash-language-server",
    config = {},
  },

  -- Planned languages (lazy-activated when you open C/C++ or TS/JS files)
  clangd = {
    bin = "clangd",
    config = {
      cmd = { "clangd", "--background-index", "--clang-tidy" },
    },
  },
  vtsls = {
    bin = "vtsls",
    config = {},
  },

  -- Neovim config editing
  lua_ls = {
    bin = "lua-language-server",
    config = {
      settings = {
        Lua = {
          runtime = { version = "LuaJIT" },
          diagnostics = { globals = { "vim", "Snacks" } },
          workspace = {
            checkThirdParty = false,
            library = { vim.env.VIMRUNTIME },
          },
          telemetry = { enable = false },
        },
      },
    },
  },
}

-- Optional Nix LSP: enabled automatically whenever `nil` is on PATH
local OPTIONAL_SYSTEM_SERVERS = {
  nil_ls = { bin = "nil", config = {} },
}

local function should_mason_auto_install()
  local is_nixos = vim.fn.filereadable("/etc/NIXOS") == 1
  local has_nix_ld = (vim.env.NIX_LD ~= nil and vim.env.NIX_LD ~= "")
  return (not is_nixos) or has_nix_ld
end

-- Attach Zed-like (Vim-safe) LSP keymaps whenever any server attaches
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "LSP: " .. desc })
    end

    -- Navigation (Zed Vim parity; zero conflicts with standard Vim)
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gy", vim.lsp.buf.type_definition, "Go to type definition")
    map("n", "gI", vim.lsp.buf.implementation, "Go to implementation")

    -- References & Symbols via Snacks picker
    map("n", "gA", function()
      Snacks.picker.lsp_references()
    end, "Find all references")
    map("n", "gs", function()
      Snacks.picker.lsp_symbols()
    end, "Document symbols")
    map("n", "gS", function()
      Snacks.picker.lsp_workspace_symbols()
    end, "Workspace symbols")

    -- Actions, Rename & Hover (keeps `cd` and `gh` untouched)
    map("n", "K", vim.lsp.buf.hover, "Hover documentation")
    map({ "n", "v" }, "g.", vim.lsp.buf.code_action, "Code actions")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol (also grn)")

    -- Diagnostics navigation (Zed g]/g[ alongside Neovim native ]d/[d)
    map("n", "g]", function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, "Next diagnostic")
    map("n", "g[", function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, "Previous diagnostic")
  end,
})

return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      {
        "mason-org/mason.nvim",
        opts = {
          ui = { border = "rounded" },
        },
      },
      {
        "mason-org/mason-lspconfig.nvim",
        version = "^2",
      },
    },
    config = function()
      -- Share blink.cmp completion capabilities across all servers
      local ok_blink, blink = pcall(require, "blink.cmp")
      if ok_blink then
        vim.lsp.config("*", {
          capabilities = blink.get_lsp_capabilities(),
        })
      end

      -- Configure each server via Neovim 0.12 native vim.lsp.config
      local mason_ensure = {}
      local allow_mason = should_mason_auto_install()

      for name, spec in pairs(SERVERS) do
        if spec.config and next(spec.config) ~= nil then
          vim.lsp.config(name, spec.config)
        end

        -- Prefer system/Nix binary on PATH before asking Mason to download
        if allow_mason and vim.fn.executable(spec.bin) == 0 then
          table.insert(mason_ensure, name)
        end
      end

      require("mason-lspconfig").setup({
        ensure_installed = mason_ensure,
        automatic_enable = { exclude = { "copilot" } },
      })

      -- Explicitly enable every server whose binary is already on PATH (NixOS / system)
      for name, spec in pairs(SERVERS) do
        if vim.fn.executable(spec.bin) == 1 then
          vim.lsp.enable(name)
        end
      end

      for name, spec in pairs(OPTIONAL_SYSTEM_SERVERS) do
        if vim.fn.executable(spec.bin) == 1 then
          if spec.config and next(spec.config) ~= nil then
            vim.lsp.config(name, spec.config)
          end
          vim.lsp.enable(name)
        end
      end

      require("config.copilot").setup()
    end,
  },
}
