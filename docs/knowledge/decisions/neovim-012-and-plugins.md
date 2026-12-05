---
type: Decision
title: Neovim 0.12 and Plugins
description: Choices for Neovim 0.12 built-in features vs plugins, Catppuccin Macchiato theme, Noice vs ui2, breadcrumbs, and dropped NVF options.
tags: [decision, neovim, plugins, theme, ui]
status: stable
generated:
  by: antigravity/gemini-4-neon
  at: 2026-11-29T16:34:00Z
sources:
  - id: nvim-012-news
    resource: https://neovim.io/doc/user/news-0.12.html
    title: Neovim 0.12 Release Notes
  - id: nvf-rl-2612
    resource: https://github.com/NotAShelf/nvf/blob/main/docs/manual/release-notes/rl-26.12.md
    title: NVF 26.12 Release Notes
---

# Neovim 0.12 and Plugins

## Core vs Plugin Policy

- **Never mix `vim.pack` with Nix-managed NVF plugins.** All plugins must come from `nvf` modules or `vim.extraPlugins`.
- **Adopted from Neovim 0.12 core**: Visual `an` / `in` incremental selection (treesitter nodes + LSP `selectionRange`) replaces the removed `nvim-treesitter` `incrementalSelection` mappings.[^nvim-012-news]
- **Kept on purpose (core is not a drop-in)**: `blink-cmp` / `nvim-cmp`, `luasnip`, `tiny-inline-diagnostic`, `conform.nvim`, `nvim-lint`, `telescope`, `fzf-lua`, `neo-tree`, `diffview` (required by `gitlineage`), `gitsigns`, `SchemaStore-nvim`, `fidget`, and `lualine`.

## Cmdline and Messages UI

- **`noice.nvim` + `nvim-notify`** stay enabled (`modules/nvim/ui.nix`, `modules/nvim/default.nix`) for the centered floating command-palette cmdline.
- Neovim 0.12 experimental **`ui2`** was evaluated and kept disabled (`vim.ui.ui2.enable = false`) because it does not replace Noice's centered popup.

## Theme (`catppuccin` `macchiato`)

- `vim.theme` is set to `catppuccin` with `style = "macchiato"` in `modules/nvim/default.nix` (changed from `frappe` on 2026-11-29).
- Both `nvf` `main` and the custom `luaConfigPre` `require("catppuccin").setup { ... }` block set `auto_integrations = false` to avoid runtime errors with newer upstream `catppuccin` defaults.[^nvf-rl-2612]

## NVF 26.12 Breaking Changes Applied

- **Breadcrumbs**: `vim.ui.breadcrumbs` was removed in `nvf` 26.12 and rebuilt under `vim.statusline.lualine.integrations.breadcrumbs`.[^nvf-rl-2612] This repo enables `navbuddy.enable = true` (which automatically loads `nvim-navic`); `navbuddy` and `vanilla` are mutually exclusive and enforced by an `nvf` assertion.
- **Minimap**: `vim.minimap.codewindow` was dropped in `nvf` 26.12 until upstream `codewindow.nvim` supports `nvim-treesitter` `main`. Do not set `minimap.codewindow.enable`.
- **Treesitter mappings**: `vim.treesitter.mappings` was removed in `nvf` 26.12; keep it omitted.
- **Spellcheck**: `vim-dirtytalk` (`spellcheck.programmingWordlist`) was removed in `nvf` 26.12 as unmaintained; do not reference it.

[^nvim-012-news]: Neovim 0.12 News (`:help news-0.12`)
[^nvf-rl-2612]: NVF 26.12 Release Notes (`docs/manual/release-notes/rl-26.12.md`)
