{
  lib,
  stdenv,
  fetchurl,
  perl,
  bdftopcf,
  fontforge,
  SDL,
  SDL_image,
  mkfontscale,
}:

let
  perlenv = perl.withPackages (
    p: with p; [
      TextCharWidth
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "unscii";
  version = "2.1";

  src = fetchurl {
    url = "http://viznut.fi/unscii/unscii-${finalAttrs.version}-src.tar.gz";
    sha256 = "0msvqrq7x36p76a2n5bzkadh95z954ayqa08wxd017g4jpa1a4jd";
  };

  nativeBuildInputs = [
    perlenv
    bdftopcf
    fontforge
    SDL
    SDL_image
    mkfontscale
  ];

  # Fixes shebang -> wrapper problem on Darwin
  postPatch = ''
    for perltool in *.pl; do
      substituteInPlace Makefile \
        --replace "./$perltool" "${perlenv}/bin/perl ./$perltool"
    done
  '';

  makeFlags = [
    "CC=${stdenv.cc.targetPrefix}cc"
  ];

  preConfigure = ''
    patchShebangs .
  '';

  postBuild = ''
    # compress pcf fonts
    gzip -9 -n *.pcf
  '';

  installPhase = ''
    # install fonts for use in X11 and GTK applications
    install -m444 -Dt "$out/share/fonts/misc"     *.pcf.gz
    install -m444 -Dt "$out/share/fonts/opentype" *.otf
    mkfontdir   "$out/share/fonts/misc"
    mkfontscale "$out/share/fonts/opentype"

    # install other formats in $extra
    install -m444 -Dt "$extra/share/fonts/truetype" *.ttf
    install -m444 -Dt "$extra/share/fonts/svg"      *.svg
    install -m444 -Dt "$extra/share/fonts/web"      *.woff
    install -m444 -Dt "$extra/share/fonts/misc"     *.hex
    mkfontscale "$extra"/share/fonts/*
  '';

  outputs = [
    "out"
    "extra"
  ];

  meta = {
    description = "Bitmapped character-art-friendly Unicode fonts";
    license =
      with lib.licenses;
      AND [
        # unscii-16-full, which incorporates glyphs from GNU Unifont
        (WITH gpl2Plus fontException)
        # All other variants
        publicDomain
      ];
    maintainers = [ lib.maintainers.raskin ];
    homepage = "http://viznut.fi/unscii/";
  };
})
