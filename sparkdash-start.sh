#!/usr/bin/env bash
# sparkDash launcher wrapper: bin/nemochonk start returns after the server is ready
# but the container keeps running. Stay alive while the container exists so the
# Models panel shows Running; exit once it is removed (Stop uses stop.sh).
set -uo pipefail
cd -- "$(dirname -- "$(readlink -f -- "$0")")"
NAME=nemochonk
if docker container inspect "$NAME" >/dev/null 2>&1; then
  if [ "$(docker inspect -f '{{.State.Running}}' "$NAME" 2>/dev/null)" = "true" ]; then
    echo "[sparkdash] $NAME is already running; attaching watcher without restarting"
  else
    echo "[sparkdash] container $NAME exists but is not running; removing it first"
    ./bin/nemochonk stop || exit $?
    ./bin/nemochonk start || exit $?
  fi
else
  ./bin/nemochonk start || exit $?
fi
echo "[sparkdash] $NAME running; watcher attached (Stop runs stop.sh)"
# --restart=no: if the engine crashes the container stays behind as "exited".
# Watch State.Running (not existence) so Models says stopped then, not forever Running.
while [ "$(docker inspect -f '{{.State.Running}}' "$NAME" 2>/dev/null)" = "true" ]; do sleep 3; done
echo "[sparkdash] container $NAME is no longer running"
