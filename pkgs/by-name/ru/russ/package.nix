{
  lib,
  fetchFromGitHub,
  pkg-config,
  rustCrates,
  rustPlatform,
  sqlite,
}:

rustPlatform.buildRustPackage {
  pname = "russ";
  version = "0.5.0";

  src = fetchFromGitHub {
    owner = "ckampfe";
    repo = "russ";
    rev = "b21aa80ebc9dc2668463386f9eb270b1782d5842";
    hash = "sha256-/76CvSBYim831OZzLhsj2Hm+0hoY/FLtKQqt19E5YOI=";
  };

  cargoHash = "sha256-G2s/IggPXfi7FXOoM5s9I9PEphYHjEdg9W1LCAxIk1M=";

  allowOutdatedCrates = [
    "rustls@0.22"
    "rustls-webpki@0.102"
  ];

  nativeBuildInputs = [
    rustCrates.ring_0_17
    rustCrates.webpki-roots_0_26
    pkg-config
  ];

  buildInputs = [ sqlite ];

  # tests are network based :(
  doCheck = false;

  meta = {
    changelog = "https://github.com/ckampfe/russ/blob/master/CHANGELOG.md";
    description = "TUI RSS reader with vim-like controls and a local-first, offline-first focus";
    homepage = "https://github.com/ckampfe/russ";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ blusk ];
    mainProgram = "russ";
  };
}
