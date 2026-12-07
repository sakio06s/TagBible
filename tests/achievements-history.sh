#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
docker start tagbible-resolution-test >/dev/null
docker exec -i tagbible-resolution-test psql -U postgres -v ON_ERROR_STOP=1 -c 'drop schema if exists tagbible_ach cascade;' >/dev/null 2>&1
sh tests/account-resolution-db.sh >/tmp/ach-history-base.log 2>&1
node scripts/generate-achievements.cjs
for file in tests/achievements-history.sql cloud/upgrade-achievements.sql cloud/upgrade-achievements.sql tests/achievements-history-check.sql; do
 docker exec -i tagbible-resolution-test psql -U postgres -v ON_ERROR_STOP=1 < "$file" >/tmp/ach-history-test.log 2>&1 || { cat /tmp/ach-history-test.log;exit 1; }
done
printf '%s\n' 'PASS historical migration: original snapshot hash unchanged, 40 unique dates, former-member group attribution, milestones/halos backfilled, no fabricated targets or notifications, safe re-run'
