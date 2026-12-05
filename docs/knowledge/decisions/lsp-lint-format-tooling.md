---
type: Decision
title: LSP, Lint, and Format Tooling
description: Design choices for OpenTofu validation, YAML/Helm SchemaStore sharing, language servers, and Conform autoformat controls.
tags: [decision, lsp, linting, formatting, opentofu, yaml, go]
status: stable
generated:
  by: antigravity/gemini-4-neon
  at: 2026-11-29T16:34:00Z
sources:
  - id: ide-lsp
    resource: ../../../modules/nvim/ide/lsp.nix
    title: IDE LSP configuration
  - id: shared-default
    resource: ../../../modules/nvim/default.nix
    title: Shared NVF configuration
  - id: ide-formatter
    resource: ../../../modules/nvim/ide/formatter.nix
    title: IDE Conform formatter configuration
---

# LSP, Lint, and Format Tooling

## OpenTofu / Terraform Stack

- **LSP (`tofu-ls`)**: Enabled in `modules/nvim/ide/lsp.nix` using `pkgs.tofu-ls` (from `nixos-26.11`), while `terraform-ls.enable = false` prevents duplicate attachment.[^ide-lsp]
- **Validation gap**: `tofu-ls` (`<= 0.5.3`) stubs `OpTypeTofuValidate` upstream, so `experimentalFeatures.validateOnSave = true` alone does not emit validation diagnostics.[^ide-lsp]
- **Linter workaround (`nvim-lint`)**: `modules/nvim/default.nix` defines a custom `tofu_validate` linter (`tofu validate -json`) that mirrors module-wide diagnostics across loaded buffers, paired with a module-scoped `tflint` (avoiding stock `nvim-lint`'s `--recursive` full-repo fan-out) and a custom `lint_function` that sets `cwd` to the buffer's directory.[^shared-default]
- **Formatting**: Uses `opentofu` (`terraform_fmt`) via `conform.nvim`.

## YAML and Helm Schema Validation

- Both `yaml-language-server` (`modules/nvim/lsp.nix`) and `helm-ls` (`modules/nvim/ide/lsp.nix`) disable built-in `schemaStore` and consume the shared Lua expression `config.os76NvfCfg.yamlSchemastoreSchemas`, backed by `SchemaStore-nvim` and `os76NvfCfg.yamlExtraSchemas`.[^shared-default]
- Custom filetypes for Helm templates (`**/templates/**/*.yaml`, `**/values*.yaml`, `**/helmfile.d/**/*.yaml`), `*.tfvars` (`terraform-vars`), `*.tofu` (`opentofu`), and Nginx configs are registered via `vim.filetype.add()` in `luaConfigPre`.

## Other Language Tooling

- **Go**: `gopls` (with inlay hints, codelenses, `gofumpt`, `staticcheck`) + `golangci_lint_ls` + `nvim-lint` `golangcilint`; Conform runs `goimports` then `gofumpt` (language-module `go.format.enable = false` to avoid conflicting with the multi-formatter Conform pipeline).
- **Bash**: `languages.bash.lsp.enable = false` due to high CPU usage; relies on `shellcheck` (`nvim-lint`) + `shfmt` (`conform.nvim`) and a `BufEnter`/`BufLeave` autocmd enabling `virtual_text` diagnostics for `*.sh`.
- **Nix**: `nixd` LSP + `nixfmt` via `conform.nvim` and `languages.nix.format`.
- **Python**: `ruff` via `nvim-lint`, `conform.nvim`, and `languages.python`.

## Autoformat Controls (`conform.nvim`)

- `modules/nvim/ide/formatter.nix` checks `vim.b[bufnr].disable_autoformat` in `format_on_save` (`timeout_ms = 500`, `lsp_format = "fallback"`).[^ide-formatter]
- `modules/nvim/ide/default.nix` registers `FileType` autocmds controlled by `os76NvfCfg.terraformAutoformat` and `os76NvfCfg.yamlAutoformat` to set `vim.b.disable_autoformat = true` when disabled.

[^ide-lsp]: IDE LSP module `modules/nvim/ide/lsp.nix`
[^shared-default]: Shared NVF module `modules/nvim/default.nix`
[^ide-formatter]: IDE Conform module `modules/nvim/ide/formatter.nix`
