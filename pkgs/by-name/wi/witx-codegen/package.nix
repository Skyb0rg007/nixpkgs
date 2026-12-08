{
  lib,
  fetchCrate,
  nix-update-script,
  rustPlatform,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "witx-codegen";
  version = "0.11.4";
  __structuredAttrs = true;

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-LnR8TnrM7GafUQoXSZIn4ac3o0rg4SRT7LUAwJn8s+M=";
  };

  cargoHash = "sha256-AxP2jh/qfWDFn0YmW/XgCmZwnRaEsxwAzR54pRE+emA=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "WITX code and documentation generator for AssemblyScript, Zig, Rust and more";
    homepage = "https://github.com/jedisct1/witx-codegen";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.zebreus ];
    mainProgram = "witx-codegen";
    platforms = lib.platforms.all;
  };
})
