{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  cython,
  editables,
  hatchling,
  mypy-protobuf,
  setuptools,

  # build inputs
  cargo,
  cmake,
  protoc,
  rustc,
  rustCrates,
  rustPlatform,

  # dependencies (including optional)
  cryptography,
  pandas,
  protobuf,
  pyarrow,
  pytz,
  tomlkit,

  # check inputs
  brotli,
  hypothesis,
  numpy,
  pytest-rerunfailures,
  pytest-timeout,
  pytest-xdist,
  pytestCheckHook,
  requests,
  tzdata,
  zstandard,

  # passthru
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "snowflake-connector-python";
  version = "5.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "snowflakedb";
    repo = "drivers";
    tag = "snowflake-connector-python/${finalAttrs.version}";
    hash = "sha256-DN0leGnaDXorOApbEnEnSdHGKK55v5h+LLGWBrwWrag=";
  };

  sourceRoot = "${finalAttrs.src.name}/python";

  cargoRoot = "..";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    hash = "sha256-bNaQWBONerocQhBVsZS54SQwZsurry6Q+0JjaI97VI8=";
  };

  build-system = [
    cython
    editables
    hatchling
    mypy-protobuf
    setuptools
  ];

  # Upstream holds these back for a specific version of the FIPS module, which is not enabled here
  postPatch = ''
    chmod -R u+w ..
    substituteInPlace ../Cargo.toml \
      --replace-fail 'rustls-webpki = { path = "sf_core/third_party/rustls-webpki" }' ""
    substituteInPlace ../sf_core/Cargo.toml \
      --replace-fail 'rustls-webpki = "=' 'rustls-webpki = "' \
      --replace-fail 'h2 = "=' 'h2 = "' \
      --replace-fail 'aws-lc-fips-sys = { version = "=0.13.17"' 'aws-lc-fips-sys = { version = "*"' \
      --replace-fail 'aws-lc-rs = ">=1.13.2, <1.18"' 'aws-lc-rs = "1.13.2"'
  '';

  nativeBuildInputs = [
    rustCrates.h2_0_4
    rustCrates.openssl_0_10
    rustCrates.rustls_0_23
    rustCrates.webpki-roots_1
    cargo
    cmake
    protoc
    rustc
    rustPlatform.cargoSetupHook
  ];

  # aws-lc-sys / zstd-sys build C code via cmake
  dontUseCmakeConfigure = true;

  env.PROTOC = lib.getExe' protoc "protoc";

  preBuild = ''
    export PROTO_CARGO_TARGET_DIR=$NIX_BUILD_TOP/proto-cargo-target
    export CORE_CARGO_TARGET_DIR=$NIX_BUILD_TOP/core-cargo-target
  '';

  dependencies = [
    cryptography
    protobuf
    pytz
    tomlkit
  ];

  pythonRelaxDeps = [
    "protobuf"
  ];

  optional-dependencies = {
    pandas = [
      pandas
      pyarrow
    ];
    pyarrow = [ pyarrow ];
  };

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  nativeCheckInputs = [
    brotli
    hypothesis
    numpy
    pytest-rerunfailures
    pytest-timeout
    pytest-xdist
    pytestCheckHook
    requests
    tzdata
    zstandard
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  enabledTestPaths = [ "tests/unit" ];

  disabledTestPaths = [
    # Requires a running WireMock server (Java jar not packaged)
    "tests/unit/test_log_batch_telemetry_async.py"
  ];

  disabledTests = [
    # Tests connect to the internet
    "test_aks_path_plumbs_mi_token_to_api"
    "test_status_when_num_of_chunks_is_zero"
    "test_test_socket_get_cert"
    # Missing .wiremock/wiremock-standalone.jar
    "test_wiremock"
    # Timing-sensitive, flaky on busy builders
    "test_get_application_path_is_fast_on_deep_call_stacks"
    # expectes an older (pinned) numpy
    "test_dict_cursor_fetch_rows_are_dicts"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^snowflake-connector-python/([0-9.]+)$"
    ];
  };

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [
    "snowflake.connector"
    "snowflake.connector._core.sf_core_python"
    "snowflake.connector._internal.arrow_stream_iterator"
  ];

  meta = {
    description = "Snowflake Connector for Python";
    homepage = "https://github.com/snowflakedb/drivers/tree/main/python";
    changelog = "https://github.com/snowflakedb/drivers/blob/${finalAttrs.src.tag}/python/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ sarahec ];
  };
})
