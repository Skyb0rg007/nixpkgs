# nixpkgs-update: no auto update
{
  lib,
  stdenv,
  wrapFirefox,
  gpgme,
  gnupg,
  sequoia-octopus-librnp,
}:

browser:

lib.makeOverridable (
  {
    # Replace Thunderbird's bundled RNP OpenPGP backend with the
    # Sequoia-based drop-in replacement (sequoia-octopus-librnp).
    useSequoiaOctopus ? false,
    ...
  }@args:

  assert lib.assertMsg (
    useSequoiaOctopus -> stdenv.hostPlatform.isLinux
  ) "${browser.name}: useSequoiaOctopus is only supported on Linux.";

  (wrapFirefox browser (
    {
      libName = "thunderbird";
    }
    // removeAttrs args [ "useSequoiaOctopus" ]
  )).overrideAttrs
    (old: {
      # Keep update tools from treating the wrapper as the source package.
      pos = __curPos;

      # Thunderbird's native GPG support does not yet support smartcards.
      # The official upstream recommendation is to configure fall back to gnupg
      # using the Thunderbird config `mail.openpgp.allow_external_gnupg`
      # and GPG keys set up; instructions with pictures at:
      # https://anweshadas.in/how-to-use-yubikey-or-any-gpg-smartcard-in-thunderbird-78/
      # For that to work out of the box, it requires `gnupg` on PATH and
      # `gpgme` in the platform dynamic library search path.
      buildCommand =
        old.buildCommand
        + ''
          wrapProgram "$executablePath" \
            --prefix ${
              if stdenv.hostPlatform.isDarwin then "DYLD_LIBRARY_PATH" else "LD_LIBRARY_PATH"
            } ':' "${lib.makeLibraryPath [ gpgme ]}" \
            --prefix PATH ':' "${lib.makeBinPath [ gnupg ]}"
        ''
        # Thunderbird loads librnp from the directory of libxul, which resolves
        # into the wrapper because the executable is copied rather than linked.
        + lib.optionalString useSequoiaOctopus ''
          if [[ ! -e "$libDir/librnp.so" ]]; then
            echo "cannot find librnp.so in $libDir to replace with sequoia-octopus-librnp"
            exit 1
          fi
          ln -sfT "${lib.getLib sequoia-octopus-librnp}/lib/libsequoia_octopus_librnp.so" "$libDir/librnp.so"
        '';
    })
)
