## Prerequisites

- [Nix](https://nixos.org/) with flakes enabled
- [direnv](https://direnv.net/) + [nix-direnv](https://github.com/nix-community/nix-direnv) _(recommended)_

## Development

- `direnv allow` (or `nix develop`) — enter the development shell and install git hooks
- `nix fmt` — format tracked files
- `nix flake check` — run all checks locally
