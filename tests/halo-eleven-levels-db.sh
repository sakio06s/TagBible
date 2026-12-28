#!/bin/sh
# Named disposable Docker database ONLY. Never accepts a production URL.
set -eu
cd "$(dirname "$0")/.."
sh tests/achievements-db.sh > /tmp/halo11-baseline-test.log 2>&1
for f in tests/halo-eleven-levels-legacy.sql cloud/upgrade-halo-eleven-levels.sql cloud/upgrade-halo-eleven-levels.sql tests/halo-eleven-levels.sql; do
 docker exec -i tagbible-resolution-test psql -U postgres -v ON_ERROR_STOP=1 < "$f" > /tmp/halo11-upgrade-test.log 2>&1 || { cat /tmp/halo11-upgrade-test.log; exit 1; }
done
printf '%s\n' 'PASS eleven-stage halo upgrade: legacy backup, rerun, original unlock timestamps, 21/24/27/30/33-day levels, ring/star counts and level-11 award constraint'
