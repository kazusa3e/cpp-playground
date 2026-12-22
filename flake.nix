{
  description = "lit development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      systems = [
        "x86_64-linux"
      ];

      forEachSystem = f: nixpkgs.lib.genAttrs systems f;

      llvmOf = p: p.llvmPackages_21;

      stdenvs = {
        clang = p: (llvmOf p).stdenv;
        gcc = p: p.gccStdenv;
      };

      mkShellFor =
        system: toolchainName:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        (pkgs.mkShell.override { stdenv = stdenvs.${toolchainName} pkgs; }) {
          name = "lit-${toolchainName}";
          env = {
            LIT_BUILD_SUFFIX = "-${toolchainName}";

            CMAKE_GENERATOR = "Ninja";

            CCACHE_DIR = "$HOME/.cache/ccache/lit";
            CMAKE_C_COMPILER_LAUNCHER = "ccache";
            CMAKE_CXX_COMPILER_LAUNCHER = "ccache";
          };

          buildInputs = with pkgs; [
            catch2_3
          ];

          nativeBuildInputs =
            with pkgs;
            [
              cmake
              ninja
              ccache
              editorconfig-checker
            ]
            ++ [
              (llvmOf pkgs).clang-tools
              (llvmOf pkgs).llvm
            ];

          packages = with pkgs; [
            gdb
            lldb
          ];
        };

    in
    {
      devShells = forEachSystem (system: rec {
        default = clang;
        clang = mkShellFor system "clang";
        gcc = mkShellFor system "gcc";
      });

      formatter = forEachSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
