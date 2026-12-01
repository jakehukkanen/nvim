# Modular Zed-Like Neovim Configuration

A clean, readable, zero-`sudo` Neovim (`v0.11+` / `v0.12`) configuration mirroring **Zed's Vim editing experience** + **`flash.nvim`**, focused on **agentic code review**, **assignment scratchpads**, and **Antigravity CLI (`agy`)** integration.

## Install

- **macOS**
  ```sh
  git clone https://github.com/jakehukkanen/nvim.git ~/.config/nvim
  ```
- **Linux**
  ```sh
  git clone https://github.com/jakehukkanen/nvim.git ~/.config/nvim
  ```
- **Windows (PowerShell)**
  ```powershell
  git clone https://github.com/jakehukkanen/nvim.git "$env:LOCALAPPDATA\nvim"
  ```

## Module Layout

> For architecture details, invariants, and step-by-step playbooks for adding new languages, UI elements, toggles, or keymaps, see [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) (and [`AGENTS.md`](AGENTS.md) for agentic edits).

```text
~/.config/nvim/
├── init.lua                    # Entrypoint: leader, core modules, lazy.nvim
├── AGENTS.md                   # Guardrails for agentic maintenance
├── docs/
│   └── ARCHITECTURE.md         # Boot order, invariants & extension playbooks
├── nix/
│   └── packages.nix            # Copy-paste NixOS / Home Manager LSP & tool list
└── lua/
    ├── config/
    │   ├── ui_state.lua        # Persistent Nerd Font, theme, autoformat & Copilot state
    │   ├── options.lua         # Zed-like defaults (autoread, undo, splits, etc.)
    │   ├── keymaps.lua         # Core & Vim-safe keymaps
    │   ├── autocmds.lua        # Auto-reload on agent edits, yank hl, indents
    │   ├── agy.lua             # Right-side Antigravity CLI (`agy`) drawer
    │   ├── copilot.lua         # Native GitHub Copilot inline completions + toggle
    │   └── lazy.lua            # Zero-sudo lazy.nvim bootstrapper
    └── plugins/
        ├── colorschemes.lua    # Ayu Mirage (default), One Dark Pro, Kanagawa Dragon
        ├── editor.lua          # flash.nvim, nvim-surround, mini.pairs, which-key
        ├── snacks.lua          # Explorer sidebar, fuzzy picker, scratchpads, terminal, words
        ├── treesitter.lua      # Parsers, folding & Zed textobjects
        ├── lsp.lua             # Neovim 0.12 native LSP + NixOS-aware Mason
        ├── completion.lua      # blink.cmp (SuperTab) + friendly-snippets
        ├── formatting.lua      # conform.nvim (format on save ON by default)
        ├── review.lua          # diffview.nvim + gitsigns.nvim + trouble.nvim
        └── ui.lua              # Minimal Zed-style lualine statusline & buffer bar
```

## Keybindings Cheatsheet

> **Vim-safe rule:** Nothing besides `s` (`flash.nvim`) and `<S-h>`/`<S-l>` (buffer switching) shadows standard Vim actions. Pause after pressing `<Space>` to browse all bindings in `which-key`.

### Core & Zed Vim Parity
| Key | Mode | Action |
| :--- | :--- | :--- |
| `<Space>` | n/v | Leader & Localleader |
| `jk` | i | Escape to Normal mode |
| `<Tab>` / `<S-Tab>` | i | SuperTab completion (menu → Copilot ghost text → snippet → Tab) |
| `<M-]>` / `<M-[>` | i | Cycle next / previous Copilot inline suggestion |
| `s` | n/x/o | `flash.nvim` jump |
| `<leader>s` | n/x/o | `flash.nvim` Treesitter select (`S` stays standard Vim) |
| `<C-h/j/k/l>` | n/t | Move between splits (including `agy` & terminal drawers) |
| `<S-h>` / `<S-l>` | n | Previous / Next buffer (`gt`/`gT` stay Vim tabpages) |
| `<leader>bd` | n | Close buffer without breaking window layout |
| `ys` / `ds` / `cs` | n | Surround add / delete / change |
| `gc` / `gcc` | n/v | Toggle comment |
| `af`/`if`, `ac`/`ic`, `aa`/`ia` | x/o | Function, Class, Argument textobjects |
| `]m` / `[m` | n/x/o | Next / Previous function |
| `[x` / `]x` | n/x | Expand / Shrink syntax selection (Neovim 0.12 native) |

### LSP & Formatting
| Key | Mode | Action |
| :--- | :--- | :--- |
| `gd` / `gD` | n | Go to Definition / Declaration |
| `gy` / `gI` | n | Go to Type Definition / Implementation |
| `gA` | n | Find all references |
| `gs` / `gS` | n | Document symbols / Workspace symbols |
| `K` | n | Hover documentation |
| `g.` | n/v | Code actions |
| `<leader>cr` (or `grn`) | n | Rename symbol |
| `g]` / `g[` (or `]d` / `[d`) | n | Next / Previous diagnostic |
| `<leader>cd` | n | Show line diagnostics float |
| `<leader>cf` | n/v | Format buffer / selection |

### Agentic Code Review & Git
| Key | Mode | Action |
| :--- | :--- | :--- |
| `<leader>gd` | n | Side-by-side working-tree diff (`DiffviewOpen`) |
| `<leader>gm` | n | Diff current branch against `main` / `HEAD~1` |
| `<leader>gh` / `<leader>gH` | n | Current file / Repo git history |
| `<leader>gq` | n | Close Diffview |
| `<leader>gs` | n | Git status picker (changed files) |
| `<leader>gb` | n | Toggle inline git blame |
| `<leader>gr` | n | Force reload all buffers from disk (`:checktime`) |
| `]c` / `[c` | n | Next / Previous git hunk |
| `<leader>hp` / `hs` / `hu` / `hr` | n/v | Preview / Stage / Undo stage / Reset git hunk |
| `<leader>xx` / `<leader>xX` | n | Workspace / Buffer diagnostics list (`trouble.nvim`) |

### Antigravity (`agy`) Drawer
| Key | Mode | Action |
| :--- | :--- | :--- |
| `<leader>aa` | n/t | Toggle right-side `agy` TUI drawer (session persists when hidden) |
| `<leader>ac` | n | Continue last conversation (`agy -c`) |
| `<leader>an` | n | Start a fresh `agy` session |
| `<leader>as` | n/v | Send `@file:L...` reference for cursor or visual range to `agy` |
| `<leader>ad` | n | Send current line's diagnostics to `agy` |

### Files, Scratchpads & Toggles
| Key | Mode | Action |
| :--- | :--- | :--- |
| `<leader>e` | n | Toggle Zed-style left Project Explorer |
| `<leader><space>` / `<leader>ff` | n | Find files |
| `<leader>/` / `<leader>fg` | n | Live grep across project |
| `<leader>fw` | n/x | Grep word under cursor or visual selection |
| `<leader>fb` / `<leader>,` | n | Switch buffers |
| `<leader>fr` / `fc` / `fk` | n | Recent files / Command palette / Search keymaps |
| `<leader>.` / `<leader>S` | n | Toggle persistent scratchpad / Pick scratchpad |
| `<leader>tt` / `<C-/>` | n/t | Toggle bottom terminal |
| `<leader>un` | n | **Toggle Nerd Font icons ON / OFF** (ASCII mode for uni terminals) |
| `<leader>uc` | n | **Switch Colorscheme** (Ayu Mirage, One Dark Pro, Kanagawa Dragon) |
| `<leader>uf` / `uh` / `uw` / `ud` | n | Toggle autoformat / inlay hints / line wrap / diagnostic virtual text |
| `<leader>ua` | n | **Toggle Copilot inline completions ON / OFF** (`:LspCopilotSignIn` / `:LspCopilotSignOut`) |

---

## University of Helsinki (No-`sudo`) Setup

1. Everything in this config installs inside `~/.local/share/nvim` and `~/.local/state/nvim` — **no `sudo` required**.
2. If the workstation ships an older system `nvim`, unpack the official Linux tarball into `~/.local`:
   ```bash
   curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
   tar -xzf nvim-linux-x86_64.tar.gz -C ~/.local --strip-components=1
   export PATH="$HOME/.local/bin:$PATH"
   ```
3. Install **`ripgrep` (`rg`)** and **`fd`** into `~/.local/bin` without `sudo` (required for `<leader>/` live grep and fast `<leader><space>` file finding):
   ```bash
   mkdir -p ~/.local/bin

   # ripgrep (static musl binary — works on any x86_64 Linux distro)
   RG_VER=$(curl -s https://api.github.com/repos/BurntSushi/ripgrep/releases/latest | grep -oE '"tag_name": "[^"]+"' | cut -d'"' -f4)
   curl -sL "https://github.com/BurntSushi/ripgrep/releases/download/${RG_VER}/ripgrep-${RG_VER}-x86_64-unknown-linux-musl.tar.gz" \
     | tar -xz --strip-components=1 -C ~/.local/bin --wildcards '*/rg'

   # fd (static musl binary)
   FD_VER=$(curl -s https://api.github.com/repos/sharkdp/fd/releases/latest | grep -oE '"tag_name": "[^"]+"' | cut -d'"' -f4)
   curl -sL "https://github.com/sharkdp/fd/releases/download/${FD_VER}/fd-${FD_VER}-x86_64-unknown-linux-musl.tar.gz" \
     | tar -xz --strip-components=1 -C ~/.local/bin --wildcards '*/fd'
   ```
4. For **Copilot (`<leader>ua`)** on University workstations without `node` ≥ 20, unpack the official Node.js Linux tarball into `~/.local` (`curl -sL https://nodejs.org/dist/v22.14.0/node-v22.14.0-linux-x64.tar.xz | tar -xJ -C ~/.local --strip-components=1`).
5. On terminals without Nerd Fonts, press `<leader>un` (persisted automatically) or launch with:
   ```bash
   NVIM_NO_NERD_FONT=1 nvim
   ```

## NixOS Setup (LSPs & `agy`)

- **LSPs:** `lua/plugins/lsp.lua` automatically detects `/etc/NIXOS`.
  - **Pure Nix (recommended):** Add the packages in `nix/packages.nix` to `home.packages` or a project `devShell`. Mason will skip dynamic downloads and Neovim will use your Nix-built LSPs directly from `PATH`. For Copilot, uncomment `copilot-language-server` in `nix/packages.nix` (requires `nixpkgs.config.allowUnfree = true;`).
  - **Mason + `agy` via `nix-ld`:** Add `programs.nix-ld.enable = true;` to `configuration.nix` to let both Mason binaries and the prebuilt `agy` binary execute seamlessly (or install `agy` via the `antigravity-nix` community flake / `buildFHSEnv`).
