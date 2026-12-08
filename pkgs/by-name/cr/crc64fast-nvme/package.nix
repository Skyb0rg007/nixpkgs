{
  lib,
  fetchCrate,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "crc64fast-nvme";
  version = "1.2.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-iivUuzBITL+Utz9f2pT3rSZm0sw5Fg/Glx618ICgpjc=";
  };

  cargoHash = "sha256-pA5f7ydrHiJYkCvB+HTancG92aHjdy9GejhHjQpWewU=";

  postInstall = ''
    mv $out/bin/build_table $out/bin/pclmulqdq_build_table
    install -Dm644 crc64fast_nvme.h -t $out/include/
  '';

  meta = {
    description = "SIMD accelerated carryless-multiplication CRC-64/NVME checksum computation (based on Intel's PCLMULQDQ paper)";
    homepage = "https://github.com/awesomized/crc64fast-nvme";
    mainProgram = "crc_64_nvme_checksum";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ powwu ];
  };
})
