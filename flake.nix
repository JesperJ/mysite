{
  description = "A Hugo blog";

  # Hugo is pinned through this input, not the flake registry. Hextra declares
  # min_version = "0.146.0"; nixos-unstable carries 0.170.1. The EXTENDED build
  # is deliberately NOT required: Hextra ships precompiled CSS and no .scss, so
  # plain hugo (+withdeploy) is correct here. Do not "fix" this by seeking
  # hugo-extended or adding Dart Sass.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
    in
    {
      devShells = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            buildInputs = [ pkgs.hugo ];
          };
        });
    };
}
