---
type: Architecture
title: Profiles and Modules
description: Minimal vs IDE profile layering, module layout, custom os76NvfCfg options, and flake output conventions.
tags: [architecture, nix, nvf, profiles]
status: stable
generated:
  by: antigravity/gemini-4-neon
  at: 2026-11-29T16:34:00Z
sources:
  - id: flake-nix
    resource: ../../../flake.nix
    title: os76-nvf flake.nix
  - id: common-default
    resource: ../../../modules/nvim/default.nix
    title: Common NVF module
---

# Profiles and Modules

`os76-nvf` builds two Neovim profiles from a shared base module using `nvf.lib.neovimConfiguration`.[^flake-nix]

## Profile Layering

| Profile | Modules Loaded | Target Use Case |
| :--- | :--- | :--- |
| `nvim-minimal` (default) | `modules/nvim/default.nix` + `modules/nvim/minimal/default.nix` | Fast editor with core UI, `nvim-cmp`, treesitter, `yaml`/`nix`/`json`/`markdown`/`bash` basics, and lightweight linters/formatters (`ruff`, `opentofu`, `tflint`, `yamlfmt`, `golangci-lint`). |
| `nvim-ide` | `modules/nvim/default.nix` + `{ inherit os76NvfCfg; }` + `modules/nvim/ide/default.nix` | Full IDE replacing `nvim-cmp` with `blink-cmp`, adding `telescope`, `aerial-nvim`, `glow`, Go/Python/Terraform/Helm/Lua/Docker LSPs, and custom `conform.nvim` format-on-save controls. |

## Module Layout

- `modules/nvim/default.nix` — Shared configuration, custom `options.os76NvfCfg`, theme, `lualine`, `neo-tree`, `fzf-lua`, `toggleterm`, `nvim-lint`, `treesitter`, `gitsigns`, and `startify`.[^common-default]
- `modules/nvim/{lsp,formatter,languages,keymaps,ui,visuals,utility,extra-plugins}.nix` — Shared domain sub-modules imported by `default.nix`.
- `modules/nvim/minimal/default.nix` — Minimal profile overrides (`nvim-lint`, `conform-nvim` formatters, `FileType` diagnostics autocmd).
- `modules/nvim/ide/{default,lsp,formatter,extra-plugins}.nix` — IDE profile overrides (`blink-cmp`, language servers, Go/Lua/Helm/Python/OpenTofu tooling).

## Custom Options (`os76NvfCfg`)

Defined in `modules/nvim/default.nix` and configured in `flake.nix`:

- `os76NvfCfg.terraformAutoformat` (`bool`, default `true`) — Controls buffer-local `vim.b.disable_autoformat` for Terraform/OpenTofu buffers.
- `os76NvfCfg.yamlAutoformat` (`bool`, default `true`) — Controls buffer-local `vim.b.disable_autoformat` for YAML/Helm buffers.
- `os76NvfCfg.yamlExtraSchemas` (`listOf submodule`) — Central catalog of custom JSON schemas (Istio, Prometheus, Kyverno, Argo, Ansible-lint, `https-wrench`, GitHub/Gitea workflows).
- `os76NvfCfg.yamlSchemastoreSchemas` (`str`) — Generated Lua expression passed to both `yaml-language-server` and `helm-ls`. See [LSP, Lint, and Format Tooling](../decisions/lsp-lint-format-tooling.md).

## Flake Output Contract

- `packages.<system>.nvim-minimal`, `packages.<system>.nvim-ide`, `packages.<system>.default` export the full `nvf` configuration attrset (the Neovim derivation is at `.neovim`).
- `apps.<system>.nvim-minimal`, `apps.<system>.nvim-ide`, `apps.<system>.default` point directly to `${config.neovim}/bin/nvim` (used by `nix run .`, `./run-minimal.sh`, and `./run-ide.sh`).
- Because `packages.*` are attrsets rather than bare derivations, `nix flake check --no-build` fails on `packages`; build and verify via `nix build --no-link .#nvim-minimal.neovim .#nvim-ide.neovim`.

[^flake-nix]: os76-nvf `flake.nix`
[^common-default]: Common NVF module `modules/nvim/default.nix`
