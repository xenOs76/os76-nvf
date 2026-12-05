{
  enableFormat = true;
  enableTreesitter = true;
  enableExtraDiagnostics = true;

  nix = {
    enable = true;
    format = {
      enable = true;
      type = [ "nixfmt" ];
    };
    treesitter.enable = true;
    extraDiagnostics.enable = true;
    lsp = {
      enable = true;
      servers = [ "nixd" ];
    };
  };

  bash = {
    enable = true;
    format.enable = false; # managed via Conform formatters
    treesitter.enable = true;
    extraDiagnostics.enable = true;
    lsp.enable = false; # WARN: high CPU usage
  };

  markdown = {
    enable = true;
    extensions = {
      # https://github.com/OXY2DEV/markview.nvim
      markview-nvim = {
        enable = true;
        setupOpts = {
          preview = {
            enable = false;
          };
        };
      };

      # https://github.com/MeanderingProgrammer/render-markdown.nvim
      render-markdown-nvim = {
        enable = false;
      };
    };
    format.enable = true;
    treesitter.enable = true;
    extraDiagnostics.enable = true;
    lsp.enable = true;
  };

  json = {
    enable = true;
    format.enable = true;
    treesitter.enable = true;
    lsp.enable = true;
  };

  yaml = {
    enable = true;
    treesitter.enable = true;
    lsp.enable = true;
  };
}
