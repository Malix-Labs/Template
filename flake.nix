{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    systems.url = "github:nix-systems/default";

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  nixConfig = {
    extra-experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    lint-url-literals = "warn";
    log-lines = 50;
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.git-hooks.flakeModule
      ];

      systems = import inputs.systems;

      perSystem =
        {
          config,
          pkgs,
          ...
        }:
        {
          pre-commit.settings.hooks = {
            nixfmt.enable = true;
            deadnix.enable = true;
            statix.enable = true;
            actionlint.enable = true;
            zizmor = {
              enable = true;
              args = [
                "--config"
                "${(pkgs.formats.yaml { }).generate "zizmor.yml" {
                  rules.unpinned-uses.config.policies = {
                    "Malix-Labs/*" = "ref-pin";
                    "*" = "hash-pin";
                  };
                }}"
              ];
            };
            gitleaks.enable = true;
            editorconfig-checker = {
              enable = true;
              excludes = [
                "\\.lock$"
                "^LICENSE\\.md$"
                "\\.nix$"
              ];
            };
            rumdl = {
              enable = true;
              excludes = [
                "^LICENSE\\.md$"
                "^\\.github/.*"
              ];
              settings.configuration = {
                global = {
                  # git-hooks.nix passes --config from read-only /nix/store
                  cache = false;
                  disable = [
                    "MD005" # rumdl counts tabs as 1 char here vs 4 cols in MD007
                    "MD010"
                    "MD013"
                    "MD041"
                    "MD077" # CommonMark expands tabs to 4 columns
                  ];
                };
                MD007 = {
                  # CommonMark expands tabs to 4 columns (1 tab per nesting level)
                  indent = 4;
                };
                MD009 = {
                  hard-break-style = "backslash";
                };
                MD024 = {
                  siblings-only = true;
                };
                MD033 = {
                  allowed-elements = [
                    "a"
                    "abbr"
                    "br"
                    "dd"
                    "details"
                    "div"
                    "dl"
                    "dt"
                    "img"
                    "ins"
                    "kbd"
                    "li"
                    "mark"
                    "ol"
                    "p"
                    "picture"
                    "source"
                    "sub"
                    "summary"
                    "sup"
                    "table"
                    "tbody"
                    "td"
                    "th"
                    "thead"
                    "tr"
                    "ul"
                  ];
                };
              };
            };
          };

          devShells.default = pkgs.mkShell {
            inputsFrom = [ config.pre-commit.devShell ];
            packages = with pkgs; [
              gh
            ];
          };
        };
    };
}
