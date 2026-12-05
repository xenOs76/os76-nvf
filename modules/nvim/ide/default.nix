{
  pkgs,
  config,
  lib,
  ...
}:
let
  terraformAutoformat = config.os76NvfCfg.terraformAutoformat;
  yamlAutoformat = config.os76NvfCfg.yamlAutoformat;
in
{
  vim = {
    dashboard.startify = {
      customFooter = [
        " Os76-Nvf - IDE config "
      ];
    };

    extraPlugins = import ./extra-plugins.nix { inherit pkgs; };

    autocomplete = {
      nvim-cmp.enable = lib.mkForce false;
      blink-cmp = {
        enable = true;
        friendly-snippets.enable = true;
        setupOpts = {
          sources = {
            default = [
              "lsp"
              "path"
              "snippets"
              "buffer"
              "ripgrep"
            ];
          };

          cmdline = {
            keymap = {
              preset = "default";
            };
            completion = {
              list = {
                selection = {
                  preselect = false;
                };
              };
              menu = {
                auto_show = lib.generators.mkLuaInline ''
                  function(ctx)
                    return vim.fn.getcmdtype() == ":"
                  end
                '';
              };
              ghost_text = {
                enabled = true;
              };
            };
          };
          signature.enabled = true;
        };

        sourcePlugins = {
          ripgrep.enable = true;
          spell.enable = true;
        };
      };
    };

    telescope.enable = true;
    # Note: minimap.codewindow was dropped in nvf 26.12 until upstream supports
    # nvim-treesitter main (https://github.com/gorbit99/codewindow.nvim/pull/86).

    utility = {
      outline = {
        aerial-nvim.enable = true;
      };
      preview = {
        glow.enable = true;
      };
    };

    # autocmd to disable autoformat via conform-nvim.
    # It is triggered opening terraform files if
    # conform-nvim has a corresponding Lua function
    # that defines the options listed here.
    # See formatter.nix > conform-nvim > setupOpts >
    # format_on_save
    # Refs:
    # - https://www.lazyvim.org/configuration/tips#disable-autoformat-for-some-buffers
    # - https://github.com/stevearc/conform.nvim?tab=readme-ov-file#setupopts > format_on_save
    # - https://github.com/stevearc/conform.nvim/issues/192#issuecomment-2573170631
    autocmds = [
      {
        desc = "disable Terraform autoformat";
        enable = !terraformAutoformat;
        event = [ "FileType" ];
        pattern = [
          "terraform"
          "terraform-vars"
        ];
        callback = lib.generators.mkLuaInline ''
          function()
            -- print("Terraform: autoformat disabled")
            vim.b.disable_autoformat=true
          end
        '';
      }

      {
        desc = "disable Yaml autoformat";
        enable = !yamlAutoformat;
        event = [ "FileType" ];
        pattern = [
          "yaml"
          "helm"
        ];
        callback = lib.generators.mkLuaInline ''
          function()
            print("Yaml autoformat disabled")
            vim.b.disable_autoformat=true
          end
        '';
      }
    ];

    formatter = import ./formatter.nix {
      inherit pkgs;
      inherit lib;
    };

    languages = {
      lua = {
        enable = true;
        treesitter.enable = true;
        lsp.enable = true;
      };

      helm = {
        enable = true;
        treesitter.enable = true;
        lsp = {
          enable = true;
        };
      };

      go = {
        enable = true;
        format = {
          enable = false; # WARN using multiple Conform formatters instead
          type = [ "gofumpt" ];
        };
        treesitter.enable = true;
        lsp.enable = true;
      };

      python = {
        enable = true;
        format = {
          enable = true;
          type = [ "ruff" ];
        };
        treesitter.enable = true;
        lsp = {
          enable = true;
        };
      };

      terraform = {
        enable = true;
        treesitter.enable = true;
        lsp = {
          enable = true;
        };
        format = {
          enable = true;
          type = [ "opentofu" ];
        };
      };
    };

    lsp = import ./lsp.nix {
      inherit pkgs;
      inherit lib;
      inherit config;
    };

    extraPackages = with pkgs; [
      # go
      go
      gofumpt
      gotools
      gopls
      delve
      golangci-lint
      gotests

      # python
      ruff

      # opentofu (CLI for terraform-ls + Conform fmt)
      opentofu
      tflint
    ];
  };
}
