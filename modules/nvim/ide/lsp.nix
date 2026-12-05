{
  pkgs,
  lib,
  config,
  ...
}:
{
  enable = true;
  inlayHints.enable = true;
  lspconfig.enable = true;
  servers = {
    # "*" = {
    #   root_markers = [".git"];
    #   capabilities = {
    #     textDocument = {
    #       semanticTokens = {
    #         multilineTokenSupport = true;
    #       };
    #     };
    #   };
    # };

    # Disable leftover HashiCorp LS so only tofu-ls attaches.
    # https://github.com/hashicorp/terraform-ls/blob/main/docs/SETTINGS.md
    terraform-ls.enable = false;

    # validateOnSave must be init_options (initialize), not settings —
    # tofu-ls ignores workspace/didChangeConfiguration like terraform-ls.
    # NOTE: tofu-ls ≤0.5.3 (and current main) stubs OpTypeTofuValidate
    # (return nil //module.TofuValidate...), so this flag only arms the
    # didSave path. Real diagnostics come from nvim-lint tofu_validate.
    # https://github.com/opentofu/tofu-ls/blob/main/docs/SETTINGS.md
    tofu-ls = {
      cmd = lib.mkForce [
        "${lib.getExe pkgs.tofu-ls}"
        "serve"
      ];
      filetypes = [
        "terraform"
        "terraform-vars"
        "tf"
        "opentofu"
      ];
      root_markers = [
        ".terraform"
        ".git"
      ];
      init_options = {
        tofu.path = lib.getExe pkgs.opentofu;
        experimentalFeatures.validateOnSave = true;
      };
    };

    # https://www.andersevenrud.net/neovim.github.io/lsp/configurations/dockerls/
    # https://github.com/rcjsuen/dockerfile-language-server
    dockerls = {
      enable = true;
      cmd = lib.mkForce [
        "${lib.getExe pkgs.dockerfile-language-server}"
        "--stdio"
      ];
      filetypes = [ "dockerfile" ];
      rootMarkers = [ "Dockerfile" ];
      settings = {
        "dockerls" = { };
      };
    };

    # https://github.com/mrjosh/helm-ls
    helm-ls = {
      enable = true;
      # cmd = lib.mkForce ["${lib.getExe pkgs.helm-ls}" "serve"]; # WARN: do not force
      settings = {
        "helm-ls" = {
          filetypes = [
            "helm"
            "helmfile"
          ];

          rootMarkers = [ "Chart.yaml" ];

          valuesFiles = {
            mainValuesFile = "values.yaml";
            lintOverlayValuesFile = "values.lint.yaml";
            additionalValuesFilesGlobPattern = "values*.yaml";
          };

          helmLint = {
            enabled = true;
            ignoredMessages = { };
          };

          yamlls = {
            enabled = true;
            path = "${lib.getExe pkgs.yaml-language-server}";
            enabledForFilesGlob = "*.{yaml,yml}";
            diagnosticsLimit = 50;
            showDiagnosticsDirectly = true;
            config = {
              schemas = lib.generators.mkLuaInline config.os76NvfCfg.yamlSchemastoreSchemas;
              schemaStore = {
                enable = false;
                url = "";
              };
              kubernetesCRDStore = {
                enable = true; # does this really work?
                url = "https://raw.githubusercontent.com/datreeio/CRDs-catalog/refs/heads/main/";
              };
              completion = true;
              hover = true;
              validate = true;
            };
          };
        };
      };
    };

    # https://www.lazyvim.org/extras/lang/go#nvim-lspconfig
    gopls = {
      enable = true;
      #cmd = lib.mkForce ["${pkgs.gopls}/bin/gopls"];
      settings = {
        gopls = {
          codelenses = {
            gc_details = false;
            generate = true;
            regenerate_cgo = true;
            run_govulncheck = true;
            test = true;
            tidy = true;
            upgrade_dependency = true;
            vendor = true;
          };

          hints = {
            assignVariableTypes = true;
            compositeLiteralFields = true;
            compositeLiteralTypes = true;
            constantValues = true;
            functionTypeParameters = true;
            parameterNames = true;
            rangeVariableTypes = true;
          };

          analyses = {
            assign = true;
            bools = true;
            composites = true;
            erroras = true;
            httpresponse = true;
            ifaceassert = true;
            loopclosure = true;
            lostcancel = true;
            nilfunc = true;
            nilness = true;
            printf = true;
            shadow = true;
            simplifycomposites = true;
            simplifyrange = true;
            simplifyslice = true;
            stdmethods = true;
            stringintconv = true;
            structtag = true;
            unmarshal = true;
            unreachable = true;
            unusedparams = true;
            unusedvariable = true;
            unusedwrite = true;
            useany = true;
          };

          gofumpt = true;
          matcher = "Fuzzy";
          semanticTokens = true;
          staticcheck = true;
          usePlaceholders = true;
          completeUnimported = true;
          completionDocumentation = true;

          directoryFilters = [
            "-.git"
            "-.vscode"
            "-.idea"
            "-.vscode-test"
            "-node_modules"
          ];
        };
      };
    };

    golangci_lint_ls = {
      enable = true;
      cmd = [ "${pkgs.golangci-lint-langserver}/bin/golangci-lint-langserver" ];
      settings = {
        init_options = {
          command = [
            "${lib.getExe pkgs.golangci-lint}"
            "run"
            "--output.json.path"
            "stdout"
            "--show-stats=false"
            "--issues-exit-code=1"
          ];
        };
      };
    };
  };
}
