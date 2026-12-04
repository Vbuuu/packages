{
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
  lib,
  ...
}:
rustPlatform.buildRustPackage rec {
  pname = "nu_plugin_parquet";
  version = "0.26.0";

  src = fetchFromGitHub {
    owner = "fdncred";
    repo = "nu_plugin_parquet";
    rev = "v${version}";
    hash = "sha256-HHK0AkQ5U9TTofwYiKU393Ph3ATCahDL8Z9RX0lrdO4=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ zstd ];

  cargoLock = {
    lockFile = src + "/Cargo.lock";
  };

  meta = with lib; {
    mainProgram = "nu_plugin_parquet";
    description = "A nushell plugin to read and write parquet files.";
    license = licenses.mit;
  };
}
