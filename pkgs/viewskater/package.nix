{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  wayland,
  libxkbcommon,
  vulkan-loader,
  ...
}:
rustPlatform.buildRustPackage rec {
  pname = "viewskater";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "ggand0";
    repo = "viewskater";
    rev = version;
    hash = "sha256-hRq5r77NVHlGr3h5Jj4v4ux6H2vFxoqBvsnMPPsNlQY=";
  };

  cargoLock = {
    lockFile = src + "/Cargo.lock";
    outputHashes = {
      "dpi-0.1.1" = "sha256-VYSc2BSeTqjU81F+3teqAesv5fbTNnvyj0Ts121nwio=";
      "egui-winit-0.31.1" = "sha256-vm/NLKnVmOrmsM1PhLr7Cs4pIW3OwZQSsmmqCuXLQXY=";
    };
  };

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "viewskater";
      exec = "viewskater %f";
      desktopName = "Viewskater";
      categories = [
        "Graphics"
        "Viewer"
      ];
      startupWMClass = "viewskater";
      mimeTypes = [
        "image/png"
        "image/jpeg"
        "image/webp"
        "image/tiff"
        "image/bmp"
      ];
    })
  ];

  postInstall = ''
    mv $out/bin/viewskater-egui $out/bin/viewskater
  '';

  postFixup = ''
    wrapProgram $out/bin/viewskater \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          wayland
          libxkbcommon
          vulkan-loader
        ]
      }
  '';

  meta = {
    mainProgram = "viewskater";
    description = "A fast image viewer for browsing large collections of images. ";
  };
}
