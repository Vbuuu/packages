{
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libxkbcommon,
  libxcb,
  makeWrapper,
  openssl,
  vulkan-loader,
  wayland,
  fontconfig,
  lib,
  ...
}:
rustPlatform.buildRustPackage rec {
  pname = "nu_plugin_to_gui";
  version = "0.116.1";

  src = fetchFromGitHub {
    owner = "fdncred";
    repo = "nu_plugin_to_gui";
    rev = "8964ce5add702d368ce8051e194ffa4bac43cd82";
    hash = "sha256-FVCtABVI/OzjcLqNFUquDnS6ebiOsrleAP5jEuHEJB8=";
  };

  nativeBuildInputs = [
    pkg-config
    libxkbcommon
    libxcb
    makeWrapper
  ];

  buildInputs = [
    fontconfig
    openssl
    libxkbcommon
    libxcb
  ];

  postFixup = ''
    wrapProgram $out/bin/nu_plugin_to_gui \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          vulkan-loader
          wayland
        ]
      }
  '';

  cargoLock = {
    lockFile = src + "/Cargo.lock";
    outputHashes = {
      "nu-color-config-0.116.2" = "sha256-nAh45n2NLZmOkIsGTk9KybpAMBgCaWoMpoi0A2iickg=";
    };
  };

  meta = {
    mainProgram = "nu_plugin_to_gui";
    description = "Nushell plugin that uses Zed's GPUI and gpui-components";
  };
}
