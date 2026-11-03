{
  stdenvNoCC,
  fetchurl,
  lib,
  makeWrapper,
  jre_headless,
  ...
}:
let
  version = "1.11.1";
  pname = "vineflower";

in
stdenvNoCC.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/Vineflower/vineflower/releases/download/${version}/vineflower-${version}.jar";
    hash = "sha256-phXQfdu81Ik2lnT0DkLfY5wyvpVBCJCzjxc9XB4uo5w=";
  };

  dontUnpack = true;

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    install -Dm644 $src $out/share/vineflower/vineflower.jar
    makeWrapper ${jre_headless}/bin/java $out/bin/vineflower \
      --add-flags "-jar $out/share/vineflower/vineflower.jar"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Modern Java & JVM language decompiler";
    homepage = "https://vineflower.org";
    license = licenses.asl20;
    mainProgram = "vineflower";
    platforms = platforms.all;
  };
}
