{
  callPackage,
  fetchgit,
  lib,
  maven,
  jdk17,
  jdk17_headless,
  writeShellApplication,
  curl,
  coreutils,
  gnugrep,
  ...
}:
let
  version = "1.3.1-unstable-2026-12-18";

  solr = callPackage ./solr.nix { };

  server = maven.buildMavenPackage {
    pname = "eventhub-server";
    inherit version;

    src = fetchgit {
      url = "https://codeberg.org/EventHub/core.git";
      rev = "b2d99b400aea956082feec7c936ac867ee768bf6";
      hash = "sha256-RanZ8REwnAvwumiT+n279Tvx1tnLgDreQHFc4uxm87Q=";
    };

    mvnJdk = jdk17;
    mvnHash = "sha256-8DktWyS7g7pz5bzj3nyLOSY9jOWDGizoAgOw2QJY248=";
    mvnParameters = "-DskipTests";

    installPhase = ''
      runHook preInstall
      install -Dm644 target/EventHub-*-SNAPSHOT.jar $out/share/eventhub/eventhub.jar
      cp -r principals $out/share/eventhub/principals
      runHook postInstall
    '';
  };
in
writeShellApplication {
  name = "eventhub";

  runtimeInputs = [
    solr
    jdk17_headless
    curl
    coreutils
    gnugrep
  ];

  text = ''
    DATA="$(realpath -m "''${EVENTHUB_DATA:-''${XDG_DATA_HOME:-$HOME/.local/share}/eventhub}")"
    PORT="''${EVENTHUB_PORT:-8080}"
    export SOLR_PORT="''${SOLR_PORT:-8983}"
    export SOLR_HOME="$DATA/solr"
    export SOLR_LOGS_DIR="$DATA/solr-logs"
    export SOLR_PID_DIR="$DATA/solr-run"

    mkdir -p "$SOLR_HOME" "$SOLR_LOGS_DIR" "$SOLR_PID_DIR"
    [ -f "$SOLR_HOME/solr.xml" ] || install -m 644 ${solr}/share/solr/server/solr/solr.xml "$SOLR_HOME/solr.xml"
    if [ ! -d "$DATA/principals" ]; then
      cp -r ${server}/share/eventhub/principals "$DATA/principals"
      chmod -R u+w "$DATA/principals"
    fi

    for p in "$PORT" "$SOLR_PORT"; do
      if curl -s -o /dev/null --max-time 2 "http://localhost:$p"; then
        echo "Port $p is already in use (is EventHub/Solr already running?). Use other ports via EVENTHUB_PORT=... SOLR_PORT=..." >&2
        exit 1
      fi
    done

    JPID=""
    SOLR_STARTED=""
    cleanup() {
      trap - EXIT INT TERM
      if [ -n "$JPID" ]; then kill "$JPID" 2>/dev/null || true; wait "$JPID" 2>/dev/null || true; fi
      if [ -n "$SOLR_STARTED" ]; then
        echo "Stopping Solr ..."
        solr stop -p "$SOLR_PORT" >/dev/null 2>&1 || true
      fi
    }
    trap cleanup EXIT INT TERM

    echo "Starting Solr on port $SOLR_PORT ..."
    solr start -p "$SOLR_PORT" --solr-home "$SOLR_HOME" >"$SOLR_LOGS_DIR/start.log" 2>&1 \
      || { cat "$SOLR_LOGS_DIR/start.log"; exit 1; }
    SOLR_STARTED=1
    if ! curl -fs "http://localhost:$SOLR_PORT/solr/admin/cores?action=STATUS&core=eventhub" | grep -q '"instanceDir"'; then
      echo "Creating Solr core 'eventhub' ..."
      solr create -c eventhub --solr-url "http://localhost:$SOLR_PORT" >/dev/null
    fi
    chmod -R u+w "$SOLR_HOME"

    echo "Starting EventHub on http://localhost:$PORT (header: 'EventHubToken: Bearer thetoken')"
    echo "Data: $DATA - press Ctrl+C to stop"
    cd "$DATA"
    java -jar ${server}/share/eventhub/eventhub.jar \
      --server.port="$PORT" \
      --solr.url="http://localhost:$SOLR_PORT/solr" \
      --solr.collection=eventhub \
      --eventhub.repositories.principalconfigs="$DATA/principals" "$@" &
    JPID=$!
    wait "$JPID"
  '';

  passthru = { inherit server solr; };

  meta = with lib; {
    description = "EventHub core server with a local Solr instance, for adapter development";
    homepage = "https://codeberg.org/EventHub/core";
    license = licenses.agpl3Plus;
    mainProgram = "eventhub";
    platforms = platforms.unix;
  };
}
