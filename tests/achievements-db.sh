#!/bin/sh
# Disposable Docker fixture only. Never reads a production URL.
set -eu
cd "$(dirname "$0")/.."
docker start tagbible-resolution-test >/dev/null
docker exec -i tagbible-resolution-test psql -U postgres -v ON_ERROR_STOP=1 -c 'drop schema if exists tagbible_ach cascade;' >/dev/null
sh tests/account-resolution-db.sh >/tmp/tagbible-ach-base.log 2>&1
node scripts/generate-achievements.cjs
for iteration in 1 2; do
 docker exec -i tagbible-resolution-test psql -U postgres -v ON_ERROR_STOP=1 < cloud/upgrade-achievements.sql >/tmp/tagbible-ach-migration.log 2>&1
done
for file in tests/achievements-db.sql tests/weekly-deadline.sql tests/achievements-edges.sql tests/achievements-interactions.sql tests/achievements-halos.sql tests/achievements-milestones.sql tests/account-resolution-normal.sql; do
 docker exec -i tagbible-resolution-test psql -U postgres -v ON_ERROR_STOP=1 < "$file" >/tmp/tagbible-ach-test.log 2>&1 || { cat /tmp/tagbible-ach-test.log; exit 1; }
done
printf '%s\n' 'PASS achievements SQL: repeatable migration, authenticated writes, private schema, peer privacy, immutable targets, distinct dates, backfill/cancel/settlement, old/new membership, permanent badges and claim-once notifications'
