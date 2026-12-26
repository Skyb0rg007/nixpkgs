{
  lib,
  rustCrates,
  rustPlatform,
  callPackage,
  reaction,
}:
{
  # NOTE: plugins are binaries, so no special integration with the derivation is required
  # mkReactionPlugin is meant for only official plugins living in the reaction source tree
  mkReactionPlugin =
    name: extra:
    rustPlatform.buildRustPackage (
      {
        pname = name;
        inherit (reaction)
          version
          src
          patches
          postPatch
          cargoDeps
          ;
        buildAndTestSubdir = "plugins/${name}";

        meta = {
          changelog = "https://framagit.org/ppom/reaction/-/releases/v${reaction.version}";
          description = "Official reaction plugin ${name}";
          homepage = "https://framagit.org/ppom/reaction";
          license = lib.licenses.agpl3Plus;
          mainProgram = name;
          maintainers = with lib.maintainers; [ ppom ];
          platforms = lib.platforms.unix;
          teams = [ lib.teams.ngi ];
        };
      }
      // extra
      // {
        nativeBuildInputs = [
          rustCrates.h2_0_4
          rustCrates.rustls_0_23
          rustCrates.webpki-root-certs_1
          rustCrates.webpki-roots_1
        ]
        ++ extra.nativeBuildInputs or [ ];
      }
    );

  # capture all plugins except default.nix (this file)
  plugins = lib.removeAttrs (lib.packagesFromDirectoryRecursive {
    inherit callPackage;
    directory = ./.;
  }) [ "default" ];
}
