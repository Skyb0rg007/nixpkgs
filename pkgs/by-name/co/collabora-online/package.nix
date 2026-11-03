{
  autoreconfHook,
  cairo,
  cppunit,
  fetchFromGitHub,
  fetchpatch,
  lib,
  libcap,
  libpng,
  libreoffice-collabora,
  nodejs,
  pam,
  pango,
  pixman,
  pkg-config,
  poco,
  python3,
  rsync,
  stdenv,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "collabora-online";
  version = "25.04.12-4";

  src = fetchFromGitHub {
    owner = "CollaboraOnline";
    repo = "online.mirror";
    tag = "cp-${finalAttrs.version}";
    hash = "sha256-wllEcYt4gN9knUuQP64Rnt3allZOnC7xdaQsJXS2OtU=";
  };

  nativeBuildInputs = [
    autoreconfHook
    nodejs
    pkg-config
    python3
    python3.pkgs.lxml
    python3.pkgs.polib
    rsync
  ];

  buildInputs = [
    cairo
    cppunit
    libcap
    libpng
    pam
    pango
    pixman
    poco
    zstd
  ];

  enableParallelBuilding = true;

  configureFlags = [
    "--disable-setcap"
    "--disable-werror"
    "--enable-silent-rules"
    "--with-lo-path=${libreoffice-collabora}/lib/collaboraoffice"
    "--with-lokit-path=${libreoffice-collabora.src}/include"
  ];

  patches = [
    ./fix-file-server-regex.patch
  ];

  postPatch = ''
    patchShebangs browser/util/*.py coolwsd-systemplate-setup scripts/*
    substituteInPlace configure.ac --replace-fail '/usr/bin/env python3' python3
  '';

  # The browser's npm dependencies are vendored in browser/node_shrinkpack and
  # installed by upstream's `npm ci --offline`. Run it ahead of the build so
  # that the shebangs of the tools it installs can be patched. npm and the
  # fc-cache call before the unit tests need a writable HOME.
  preBuild = ''
    export HOME="$TMPDIR"
    make -C browser node_modules
    patchShebangs browser/node_modules
  '';

  # Copy dummy self-signed certificates provided for testing.
  postInstall = ''
    cp etc/ca-chain.cert.pem etc/cert.pem etc/key.pem $out/etc/coolwsd
  '';

  passthru = {
    libreoffice = libreoffice-collabora; # Used by NixOS module.
  };

  meta = {
    description = "Collaborative online office suite based on LibreOffice technology";
    license = lib.licenses.mpl20;
    maintainers = [ lib.maintainers.xzfc ];
    homepage = "https://www.collaboraonline.com";
    platforms = lib.platforms.linux;
  };
})
