---
type: Decision
title: Flake Pins and NVF Lifecycle
description: Rationale for nixpkgs 26.11, NVF release tracking, removal of nixpkgsUnstable, gitlineage-nvim fork, and nixfmt adoption.
tags: [decision, flake, nixpkgs, nvf, nixfmt]
status: stable
generated:
  by: antigravity/gemini-4-neon
  at: 2026-11-29T16:34:00Z
stale_after: 2027-05-31T00:00:00Z
sources:
  - id: nvf-releases
    resource: https://github.com/NotAShelf/nvf/releases
    title: NotAShelf/nvf Releases
  - id: nvf-rl-2612
    resource: https://github.com/NotAShelf/nvf/blob/main/docs/manual/release-notes/rl-26.12.md
    title: NVF 26.12 Release Notes
  - id: gitlineage-pr2
    resource: https://github.com/LionyxML/gitlineage.nvim/pull/2
    title: gitlineage.nvim PR #2
---

# Flake Pins and NVF Lifecycle

## `nixpkgs` and `nvf` Alignment

- **`nixpkgs`** tracks `github:NixOS/nixpkgs/nixos-26.11` (Neovim `0.12.x`).
- **`nvf`** adopted a date-based release model starting with `v26.07` (companion to `nixos-26.05`), targeting a new release 1–2 months after each Nixpkgs stable release (`v26.12` for `nixos-26.11`).[^nvf-releases]
- Because `release/26.07` remains on `nixos-26.05` and lacks 26.11 compatibility fixes (`catppuccin` `auto_integrations`, `nvim-treesitter-textobjects` setup API, `stdenv.hostPlatform.system`), `flake.nix` pins `nvf` to a tested `main` commit (`36c2bc39`, 2026-11-28, pre-`v26.12`) with `inputs.nixpkgs.follows = "nixpkgs"`.[^nvf-rl-2612]
- **Follow-up**: Switch the `nvf` pin to `github:NotAShelf/nvf/v26.12` (or `release/26.12`) once upstream tags `v26.12`.

## Removal of `nixpkgsUnstable`

- Previously, `nixpkgsUnstable` was kept solely for `pkgsUnstable.tofu-ls`.
- `tofu-ls` (`v0.5.3`) is now packaged directly in `nixos-26.11`, so `nixpkgsUnstable` was removed to avoid evaluating a second nixpkgs instance.

## `gitlineage-nvim` Fork Pin

- `gitlineage-nvim` is pinned to `github:zenangst/gitlineage.nvim?ref=fix/file-not-tracked-by-git` (`flake = false`) and built via `pkgs.vimUtils.buildVimPlugin` in `modules/nvim/extra-plugins.nix`.
- Upstream PR #2 (*"fix(git): resolve files relative to git root when cwd differs"*) remains open and unmerged, with no upstream commits since 2026-02-14.[^gitlineage-pr2] Keep the fork until PR #2 merges.

## Nix Formatter Standard (`nixfmt`)

- `nixfmt` (RFC 166 / official NixOS formatter) replaced Alejandra across `modules/nvim/formatter.nix`, `modules/nvim/ide/formatter.nix`, and `modules/nvim/languages.nix`.
- All tracked `*.nix` files in this repository are formatted with `nixfmt`; run `nixfmt --check $(git ls-files '*.nix')` before committing.

[^nvf-releases]: NotAShelf/nvf Releases
[^nvf-rl-2612]: NVF 26.12 Release Notes (`docs/manual/release-notes/rl-26.12.md`)
[^gitlineage-pr2]: `LionyxML/gitlineage.nvim` Pull Request #2
