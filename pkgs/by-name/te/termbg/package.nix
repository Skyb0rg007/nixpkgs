{
  lib,
  rustPlatform,
  fetchCrate,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "termbg";
  version = "0.6.2";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-ApcY2JbqeRP991AFumbYqWxO4GBMdeG0jBBuYv2T55o=";
  };

  cargoHash = "sha256-DL8JFMie59rN/+jh+k5o3wDjAl6/x7DbMtLDIkvIiIk=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Program for terminal background color detection";
    homepage = "https://github.com/dalance/termbg";
    changelog = "https://github.com/dalance/termbg/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ pinpox ];
    mainProgram = "termbg";
  };
})
