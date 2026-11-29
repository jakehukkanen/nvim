# ============================================================================
# nix/packages.nix — NixOS / Home Manager / devShell Companion
# ============================================================================
# On NixOS, lua/plugins/lsp.lua auto-detects /etc/NIXOS and prefers any LSP
# already on PATH instead of downloading dynamically linked Mason binaries.
#
# Option A (Pure Nix — recommended):
#   Add these packages to `home.packages` (Home Manager) or
#   `environment.systemPackages` (configuration.nix).
#
# Option B (Keep Mason + run prebuilt `agy` binary easily):
#   Enable nix-ld in configuration.nix:
#     programs.nix-ld.enable = true;
#     programs.nix-ld.libraries = with pkgs; [ stdenv.cc.cc zlib openssl ];
# ============================================================================

{ pkgs }:

with pkgs; [
  # Core editor & search dependencies
  neovim
  git
  ripgrep
  fd
  tree-sitter
  gcc

  # Daily: Python, Rust, Shell
  basedpyright
  ruff
  rust-analyzer
  rustfmt
  bash-language-server
  shellcheck
  shfmt

  # Planned: C/C++, TypeScript/JS
  clang-tools       # provides clangd + clang-format
  vtsls
  prettierd

  # Neovim config & Nix editing
  lua-language-server
  stylua
  nil
  nixfmt-rfc-style

  # GitHub Copilot inline completions (unfree — requires nixpkgs.config.allowUnfree = true)
  # copilot-language-server
]
