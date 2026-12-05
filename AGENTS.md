# Agent Instructions: os76-nvf

`os76-nvf` is a Nix flake built on [NotAShelf/nvf](https://github.com/NotAShelf/nvf) providing two Neovim profiles: **minimal** (`nvim-minimal`, default) and **IDE** (`nvim-ide`).

## Knowledge Base (Read First)

Repository architecture, pin policy, and persistent design decisions are maintained as an **Open Knowledge Format (OKF v0.2)** bundle under [`docs/knowledge/`](./docs/knowledge/index.md):

- [`docs/knowledge/index.md`](./docs/knowledge/index.md) — Bundle entrypoint and index
- [`docs/knowledge/architecture/profiles-and-modules.md`](./docs/knowledge/architecture/profiles-and-modules.md) — Profile layering, module layout, custom `os76NvfCfg` options, and flake outputs
- [`docs/knowledge/decisions/flake-pins-and-nvf-lifecycle.md`](./docs/knowledge/decisions/flake-pins-and-nvf-lifecycle.md) — `nixpkgs` (`nixos-26.11`), `nvf` release alignment, `gitlineage-nvim` fork, and `nixfmt`
- [`docs/knowledge/decisions/neovim-012-and-plugins.md`](./docs/knowledge/decisions/neovim-012-and-plugins.md) — Neovim 0.12 API/plugin choices, theme (`catppuccin` `macchiato`), `noice` vs `ui2`, breadcrumbs, and dropped options
- [`docs/knowledge/decisions/lsp-lint-format-tooling.md`](./docs/knowledge/decisions/lsp-lint-format-tooling.md) — OpenTofu (`tofu-ls` + `tofu_validate` + `tflint`), YAML/Helm `SchemaStore`, Go, Nix, and Conform autoformat toggles
- [`docs/knowledge/log.md`](./docs/knowledge/log.md) — Chronological decision log

When you make or reverse a persistent architectural, pin, plugin, or tooling decision, update the matching concept in `docs/knowledge/` and prepend an entry to `docs/knowledge/log.md`.

## Non-Negotiable Guardrails

- **Nix formatting**: Format all `*.nix` files with `nixfmt` (RFC 166). Do not reintroduce Alejandra.
- **No `vim.pack` mixing**: All plugins are managed declaratively via Nix/NVF; never add `vim.pack` calls.
- **NVF 26.12+ options**:
  - Do not use `vim.ui.breadcrumbs` (removed); use `vim.statusline.lualine.integrations.breadcrumbs.navbuddy.enable = true` (mutually exclusive with `vanilla`).
  - Do not use `vim.minimap.codewindow` (dropped until upstream supports `nvim-treesitter` `main`) or `vim.treesitter.mappings` (dropped; use Neovim 0.12 built-in `an`/`in`).
  - Keep `auto_integrations = false` in any custom `catppuccin` setup block.
- **OpenTofu diagnostics**: `tofu-ls` stubs `validateOnSave` upstream, so keep `nvim-lint`'s custom `tofu_validate` and module-scoped `tflint` intact.
- **Gitlineage fork**: Keep `zenangst/gitlineage.nvim?ref=fix/file-not-tracked-by-git` until upstream PR `LionyxML/gitlineage.nvim#2` merges.
- **Flake output contract**: `packages.<system>.nvim-{minimal,ide}` currently export the full `nvf` configuration attrset (with `.neovim` as the derivation) while `apps.<system>.nvim-{minimal,ide}` expose the runnable binary. Do not break this contract without explicit user approval.

## Build, Format, and Verification Commands

```bash
# Format all tracked Nix files
nixfmt $(git ls-files '*.nix')
nixfmt --check $(git ls-files '*.nix')

# Build both Neovim derivations
nix build --no-link --print-out-paths .#nvim-minimal.neovim .#nvim-ide.neovim

# Headless startup smoke test (replace $NVIM with built out-path/bin/nvim)
"$NVIM" --headless flake.nix \
  -c 'lua if vim.v.errmsg ~= "" then io.stderr:write(vim.v.errmsg .. "\n"); os.exit(1) end' \
  -c 'qa!'
```

Note: `nix flake check --no-build` currently fails on `packages.<system>.nvim-minimal` because it is an `nvf` config attrset rather than a bare derivation; verify builds via `.#nvim-minimal.neovim` and `.#nvim-ide.neovim`.
