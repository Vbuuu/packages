{
  stdenvNoCC,
  fetchurl,
  lib,
  makeWrapper,
  jdk17_headless,
  bashInteractive,
  lsof,
  procps,
  gawk,
  coreutils,
  ...
}:
# Solr is not in nixpkgs
stdenvNoCC.mkDerivation rec {
  pname = "solr";
  version = "9.9.0";

  src = fetchurl {
    url = "https://archive.apache.org/dist/solr/solr/${version}/solr-${version}-slim.tgz";
    hash = "sha256-G98pfSwJGyudcVC2rs+fCQYztdlibX2bCqAETlIL30w=";
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ bashInteractive ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share $out/bin
    cp -r . $out/share/solr
    makeWrapper $out/share/solr/bin/solr $out/bin/solr \
      --set-default JAVA_HOME ${jdk17_headless} \
      --set-default SOLR_ULIMIT_CHECKS false \
      --prefix PATH : ${
        lib.makeBinPath [
          bashInteractive
          lsof
          procps
          gawk
          coreutils
        ]
      }
    runHook postInstall
  '';

  meta = with lib; {
    description = "Apache Solr search platform";
    homepage = "https://solr.apache.org";
    license = licenses.asl20;
    mainProgram = "solr";
    platforms = platforms.unix;
    sourceProvenance = [ sourceTypes.binaryBytecode ];
  };
}
