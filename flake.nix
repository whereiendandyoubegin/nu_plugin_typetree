{
  description = "nu_plugin_typetree";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system}.default = pkgs.rustPlatform.buildRustPackage {
        pname = "nu_plugin_typetree";
        version = "0.118.0";
        src = ./.;
        cargoLock.lockFile = ./Cargo.lock;

        nativeBuildInputs = [ pkgs.rustPlatform.bindgenHook ];
        buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.libiconv ];

        doCheck = false;

        meta.mainProgram = "nu_plugin_typetree";
      };
    in
    {
      packages = forAllSystems (pkgs: rec {
        nu_plugin_typetree = mkTypetree pkgs;
        default = nu_plugin_typetree;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ (mkTypetree pkgs) ];
          packages = [ pkgs.rust-analyzer pkgs.clippy pkgs.rustfmt ];
        };
      });
    };
}
