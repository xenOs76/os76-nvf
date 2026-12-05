# Repository Context: os76-nvf

This document provides a high-level overview of the `os76-nvf` repository, intended for both human developers and AI coding agents.

## Purpose

`os76-nvf` is a Nix-based Neovim configuration framework. It leverages the [nvf (Neovim Flake)](https://github.com/NotAShelf/nvf) project to provide a modular, reproducible, and highly configurable Neovim environment.

The primary goal is to offer a tiered Neovim experience through "profiles," allowing users to switch between a lightweight editor and a full-featured Integrated Development Environment (IDE) seamlessly using Nix.

## Profiles

The repository defines two main profiles as Nix packages and apps:

1. **Minimal (`nvim-minimal`)**:
   - Focused on speed and essential functionality.
   - Includes basic UI improvements, core editing utilities, and minimal LSP support.
   - Entry point: `modules/nvim/minimal/default.nix`.

2. **IDE (`nvim-ide`)**:
   - A comprehensive development environment.
   - Features extensive LSP support for multiple languages (Go, Nix, Terraform, YAML, etc.).
   - Includes advanced UI components (Telescope, Neo-tree, etc.), formatting, and specialized tools.
   - Entry point: `modules/nvim/ide/default.nix`.

## Technical Architecture (Agent Context)

### Nix Structure

- **`flake.nix`**: The central entry point. It defines:
  - **Inputs**: `nixpkgs`, `nvf`, and external plugins (e.g., `gitlineage-nvim`).
  - **Outputs**: `nvim-minimal` and `nvim-ide` (under both `packages` and `apps`).
  - **Global Config**: The `os76NvfCfg` attribute set is used to pass custom parameters (like Terraform autoformat or YAML schema preferences) down to modules.

### Configuration Modules (`modules/nvim/`)

Configuration is decomposed into functional modules to maintain clarity:

- **`default.nix`**: Common configuration shared across all profiles. Includes core settings like the **Catppuccin (Macchiato)** theme, `neo-tree`, `fzf-lua`, and `toggleterm`.
- **`lsp.nix`**: Global LSP settings and server configurations.
- **`languages.nix`**: Language-specific features (Treesitter, LSP toggles).
- **`keymaps.nix`**: All custom Neovim keybindings.
- **`ui.nix`**: Visual and interface components (statusline, bufferline).
- **`extra-plugins.nix`**: Integration of non-native `nvf` plugins (e.g., `gitlineage-nvim`, `tiny-inline-diagnostic`).
- **`formatter.nix`**: Logic for code formatting using `conform.nvim`.

## Specialized Integrations

- **YAML Schemas**: Highly customized YAML support with a large catalog of schemas (Kubernetes, Istio, Prometheus, Kyverno, Argo, etc.) managed via `SchemaStore-nvim`.
- **Filetype Detection**: Custom logic for detecting Helm templates, Terraform vars, Nginx configs, and more.
- **Diagnostics**: Core Neovim diagnostics are tuned for a clean UI, often delegating to specialized plugins like `tiny-inline-diagnostic`.

## Neovim 0.12 vs plugins

Neovim comes from nixpkgs `nixos-26.11` (**0.12.x**). Compat work is an API/plugin audit, not a version bump. Do **not** mix `vim.pack` with Nix-managed NVF plugins.

### Adopted from core

| Core feature                                               | Config change                                                                             |
| ---------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| Visual **`an` / `in`** (treesitter + LSP `selectionRange`) | Preferred over `nvim-treesitter` `incrementalSelection` (left commented in `default.nix`) |

### Cmdline / messages UI

**noice.nvim** + **nvim-notify** remain enabled (`modules/nvim/ui.nix`, `default.nix`) for the floating command-palette cmdline. Experimental **ui2** was tried and reverted (`ui2.enable = false`) — it improves the bottom cmdline but does not replace Noice’s centered popup.

### Kept on purpose (core is not a drop-in)

blink-cmp / nvim-cmp, luasnip, tiny-inline-diagnostic, conform, nvim-lint, telescope, fzf-lua, neo-tree, diffview (gitlineage needs it; `:DiffTool` is only for ad-hoc dir/file compare), gitsigns, SchemaStore, fidget, lualine, and the rest of the UI/domain stack.

Optional later: try native Progress UI instead of fidget; `:packadd` Undotree/DiffTool for evaluation without removing plugins.

### Compat notes

Custom Lua / `mkLuaInline` was checked for removed 0.12 APIs (`sign_define` for diagnostics, `vim.diagnostic.disable`, `semantic_tokens.start/stop`, throw-on-`get_parser`). Re-smoke language servers after NVF pin bumps.

## Key Workflows

- **Running Profiles**:
  - `nix run .#nvim-minimal`
  - `nix run .#nvim-ide`
- **Modifying Configuration**:
  - To add a new language, update `modules/nvim/languages.nix`.
  - To change global keybindings, edit `modules/nvim/keymaps.nix`.
  - To adjust profile-specific behavior, modify the respective `default.nix` in `minimal/` or `ide/`.

## External Dependencies

- **NVF**: The core framework providing the module system for Neovim.
- **OpenTofu**: CLI and Conform formatter for Terraform/HCL; IDE LSP uses **tofu-ls** (with `nvim-lint` `tofu_validate` + `tflint` for validation).
- **Gitlineage-nvim**: A specialized plugin for git history visualization integrated into this setup.
