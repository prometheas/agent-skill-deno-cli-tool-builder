{
  description = "Deno CLI Tool Builder Skill - Development Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # Shell script testing
            bats
            shellcheck

            # Deno runtime (for testing templates)
            deno

            # Git (for submodules)
            git
          ];

          shellHook = ''
            echo "Deno CLI Tool Builder Skill - Dev Environment"
            echo ""
            echo "Available tools:"
            echo "  - bats       : Run shell script tests"
            echo "  - shellcheck : Lint shell scripts"
            echo "  - deno       : Deno runtime"
            echo ""
            echo "Run tests:  bats tests/*.bats"
            echo "Lint:       shellcheck src/scripts/*.sh"
          '';
        };
      }
    );
}
