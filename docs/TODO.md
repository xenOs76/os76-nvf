# os76-nvf

## TODO

- [x] `helm_ls` LSP and `yaml-language-server` LSP use a different way to
      provide additional Json schemas to validate YAML files. The first uses a
      static list of additional schemas provided by the variable
      `os76NvfCfg.yamlSchemas`.\
      The second uses the list of Json schemas provided by the Neovim
      Schemastore plugin. The Neovim Schemastore plugins provides a way to
      define additional Json schemas to the default list.\
      Goal of this task is to define a variable similar to
      `os76NvfCfg.yamlSchemas` that corresponds to the structure of needed by
      the Schemastore plugin and to use the current values present in
      `os76NvfCfg.yamlSchemas` to add values to the newly created variable.
- [x] Adopt **nixfmt** as the main Nix formatter (replace Alejandra in Conform).\
      Update `modules/nvim/formatter.nix` and `modules/nvim/ide/formatter.nix`
      (`formatters` + `formatters_by_ft.nix`). Rationale: RFC 166 / official
      NixOS formatter; nixpkgs CI; llm-wiki
      `synthesis/nix-formatter-choice.md`. Follow-up: reformat existing
      `*.nix` in-repo when switching so format-on-save does not churn
      unexpectedly.
- [ ] Switch the `nvf` flake input in `flake.nix` from the pre-release `main`
      commit (`36c2bc39`) to tag `v26.12` (or `release/26.12`) once
      `NotAShelf/nvf` publishes the `nixos-26.11` companion release. Update
      `docs/knowledge/decisions/flake-pins-and-nvf-lifecycle.md` and
      `docs/knowledge/log.md` accordingly.
