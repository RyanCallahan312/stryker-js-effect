{
  description = "stryker-js-effect dev shell: the formatter and runtimes the check chain shells out to";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    comment-checker = {
      url = "github:systemfsoftware/comment-checker";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gritlint.url = "github:systemfsoftware/gritlint";
    dprint.url = "github:systemfsoftware/dprint";
    pnpm-release-management = {
      url = "github:systemfsoftware/pnpm-release-management";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, comment-checker, gritlint, dprint, pnpm-release-management, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forEachSystem = fn: nixpkgs.lib.genAttrs systems (system: fn nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forEachSystem (pkgs:
        let
          system = pkgs.stdenv.hostPlatform.system;
        in
        {
          default = pkgs.mkShell {
            packages = [
              dprint.packages.${system}.default
              comment-checker.packages.${system}.comment-checker
              gritlint.packages.${system}.gritlint-unwrapped
              pkgs.nodejs_26
              pkgs.deno
              pkgs.process-compose
              pkgs.pnpm_11
              pnpm-release-management.packages.${system}.release-tools
              pnpm-release-management.packages.${system}.sandbox
            ];
          };
        });
    };
}
