# Architecture & Extension Guide

This document is the canonical reference for how this Neovim configuration boots, which module owns what, which invariants must not be broken, and the exact files to edit when adding languages, UI elements, toggles, or keymaps.

---

## 1. Boot Sequence & Module Ownership

`init.lua` is the **only** entrypoint. Every module is initialized once in this exact order:

```text
init.lua
  1. vim.g.mapleader / maplocalleader = " "   (must run before any keymap or plugin)
  2. config.ui_state.load()                   (reads ~/.local/state/nvim/ui_state.json)
  3. config.options                           (editor options, guicursor, rg grepprg, diagnostics)
  4. config.keymaps                           (core non-plugin & Vim-safe keymaps)
  5. config.autocmds                          (autoread, yank hl, indents, missing rg/fd check)
  6. config.agy.setup()                       (right-hand `agy` TUI drawer keymaps)
  7. config.lazy                              (bootstraps lazy.nvim, imports lua/plugins/*.lua)
  8. config.copilot.setup()                   (native Copilot inline completion + <leader>ua)
```

### Single-Responsibility Map

| File | Owns | Never put here |
| :--- | :--- | :--- |
| `lua/config/ui_state.lua` | Persisted toggles (`nerd_font`, `colorscheme`, `autoformat`, `copilot`), `M.icons()`, `M.apply_diagnostics()`, `User NerdFontToggled` event | Plugin-specific `require()` calls |
| `lua/config/options.lua` | `vim.opt.*` defaults (`guicursor`, `grepprg`, `autoread`, folding) | Keymaps or plugin configs |
| `lua/config/keymaps.lua` | Core Vim/split/buffer/toggle keymaps | Plugin-owned keymaps (keep those in `lua/plugins/*.lua`) |
| `lua/config/autocmds.lua` | Global autocommands (`checktime`, yank hl, 2-space indent, `rg`/`fd` check) | LSP or Treesitter autocmds |
| `lua/config/agy.lua` | Pure-Lua `agy` terminal drawer + context senders | Anything requiring external AI plugins |
| `lua/config/copilot.lua` | Native `vim.lsp.inline_completion` + `copilot` LSP toggle + secret-file exclusion | Duplicate `setup()` calls in `lsp.lua` |
| `lua/plugins/colorschemes.lua` | Theme plugins + `<leader>uc` picker | Custom highlight hacks that spoof `vim.g.colors_name` |
| `lua/plugins/editor.lua` | `flash.nvim`, `nvim-surround`, `mini.pairs`, `which-key.nvim` group labels | Core non-plugin keymaps |
| `lua/plugins/snacks.lua` | `snacks.nvim`: explorer, picker, scratchpads, terminal, indent, words, notifier | Lualine or git diff UI |
| `lua/plugins/treesitter.lua` | `nvim-treesitter` (`main`), `nvim-treesitter-textobjects` (`main`), `PARSERS` | Legacy `master`-branch `configs.setup()` calls |
| `lua/plugins/lsp.lua` | Neovim 0.12 `vim.lsp.config`/`vim.lsp.enable`, NixOS-aware Mason v2, `LspAttach` maps | `copilot` auto-enable (excluded; owned by `config/copilot.lua`) |
| `lua/plugins/completion.lua` | `blink.cmp` (`super-tab` + Copilot `<Tab>` integration) + `friendly-snippets` | LSP server definitions |
| `lua/plugins/formatting.lua` | `conform.nvim` (`formatters_by_ft` + `ui_state.autoformat()` format-on-save) | LSP server setup |
| `lua/plugins/review.lua` | `diffview.nvim`, `gitsigns.nvim`, `trouble.nvim` | General file-picker keymaps |
| `lua/plugins/ui.lua` | `lualine.nvim` bottom statusline & top buffer tabline (no winbar) | Floating pickers or diagnostics config |
| `nix/packages.nix` | Declarative NixOS / Home Manager / `devShell` package mirror | Imperative install commands |

---

## 2. Hard Invariants

Any future change (human or agentic) must preserve these six rules:

1. **Vim-safety:** Nothing besides `s` (`flash.nvim`) and `<S-h>`/`<S-l>` (buffer switching) may shadow standard Vim actions. Never map `S`, `do`, `dp`, `cd`, or `gh` globally in Normal mode.
2. **No cross-imports between `lua/plugins/*.lua`:** Every file in `lua/plugins/` must return a plain `lazy.nvim` spec table. Cross-cutting refreshes use `config.ui_state` and `User` autocommands (e.g. `User NerdFontToggled`, `ColorScheme`).
3. **Nerd Font OFF compatibility (`<leader>un` / `NVIM_NO_NERD_FONT=1`):** Any new icon must have an ASCII fallback in `lua/config/ui_state.lua` (`M.icons()`). If a plugin caches icons at setup time, subscribe to `User NerdFontToggled` to refresh live.
4. **Zero-`sudo` & NixOS portability:**
   - Never assume root access or system package managers.
   - In `lua/plugins/lsp.lua`, always check `vim.fn.executable(bin) == 1` before asking Mason to install, and skip Mason auto-install on pure NixOS (`/etc/NIXOS` without `NIX_LD`).
   - Keep `rocks.enabled = false` in `lua/config/lazy.lua` and `fuzzy.implementation = "prefer_rust"` in `lua/plugins/completion.lua`.
5. **Reputable plugins only:** Prefer Neovim 0.12 built-ins (`vim.lsp.config`, `vim.lsp.inline_completion`, `vim.treesitter.start`, `an`/`in`) over extra plugins. Only add well-maintained, widely trusted plugins.
6. **Note on lazy-loading `blink.cmp`:** `lua/plugins/lsp.lua` calls `pcall(require, "blink.cmp")` on `BufReadPre`/`BufNewFile` to attach completion capabilities to `vim.lsp.config("*")`, so `blink.cmp` loads as soon as a file is opened.

---

## 3. Extension Playbooks

### A. Add a New Language (e.g. Go, Zig, Haskell)

Edit these **4 files** (plus 1 optional):

1. **`lua/plugins/treesitter.lua`** — Add the parser name(s) to `PARSERS`.
2. **`lua/plugins/lsp.lua`** — Add an entry to `SERVERS` (or `OPTIONAL_SYSTEM_SERVERS` if you only want it enabled when already on `PATH`):
   ```lua
   gopls = {
     bin = "gopls",
     config = {}, -- optional vim.lsp.config override
   },
   ```
   *Note:* The table key must match the server name in `nvim-lspconfig/lsp/<name>.lua`, and `bin` must match the executable name on `PATH`.
3. **`lua/plugins/formatting.lua`** — Add `<filetype> = { "<formatter>" }` to `formatters_by_ft`. (`lsp_format = "fallback"` handles languages whose LSP already formats.)
4. **`nix/packages.nix`** — Add the corresponding `nixpkgs` LSP and formatter packages so NixOS stays in sync.
5. *(Optional)* **`lua/config/autocmds.lua`** — Add the filetype to the 2-space indentation autocmd if the language uses 2-space indents (default in `options.lua` is 4 spaces).

### B. Add or Modify a Single UI Element

- **Statusline segment (bottom bar):** Edit `sections.lualine_*` inside `build_lualine_opts()` in `lua/plugins/ui.lua`. Use plain text (like `ai: on` / `ai: off`) or read from `ic = ui_state.icons()` so `<leader>un` stays clean.
- **Buffer bar (top bar):** Edit `tabline` inside `build_lualine_opts()` in `lua/plugins/ui.lua`. (Winbar was intentionally removed — full path is already in `lualine_c`.)
- **Explorer / Picker / Scratchpad / Terminal / Indent:** Edit `opts` in `lua/plugins/snacks.lua`. If adding picker icons, update both branches of `build_picker_icons()`.
- **Theme:** Add the plugin spec + entry in `THEMES` in `lua/plugins/colorschemes.lua`. Only use themes with native Neovim colorscheme files (do not spoof `vim.g.colors_name`).
- **New icon:** Add both the Nerd Font glyph and ASCII fallback under `M.icons()` in `lua/config/ui_state.lua`.

### C. Add a New Persistent Toggle

1. **`lua/config/ui_state.lua`** — Add `<key> = <default>` to `M.defaults`, plus `M.<key>()` and `M.set_<key>(val)` (or `M.toggle_<key>()`).
2. **`lua/config/keymaps.lua`** (or feature module like `config/copilot.lua`) — Bind `<leader>u<letter>` to toggle it and call `vim.notify(...)`.
3. *(Optional)* **`lua/plugins/ui.lua`** — Add a compact indicator in `lualine_x` if the state should always be visible.
4. **`README.md`** — Document the binding under **Files, Scratchpads & Toggles**.

### D. Add a New Keymap

1. **Choose the owner file:**
   - Core editor / navigation / toggle → `lua/config/keymaps.lua`
   - Buffer-local LSP → `LspAttach` in `lua/plugins/lsp.lua`
   - Buffer-local Git hunk → `on_attach` in `lua/plugins/review.lua`
   - Plugin-specific → `keys = { ... }` in that plugin's file under `lua/plugins/`
2. **If adding a new `<leader><prefix>` group**, register its label in `which-key`'s `spec` table in `lua/plugins/editor.lua`.
3. **Update `README.md`** keybindings table.

---

## 4. Verification After Edits

Run a headless startup and config check after any edit:

```sh
nvim --headless \
  -c "lua vim.api.nvim_exec_autocmds('User', { pattern = 'VeryLazy' })" \
  -c "lua assert(vim.v.errmsg == '', vim.v.errmsg); print('OK')" \
  +qa
```

If you added a plugin, sync it first with:

```sh
nvim --headless "+Lazy! sync" +qa
```
