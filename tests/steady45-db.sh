#!/bin/sh
# ONLY a named disposable Docker fixture. No production URL is accepted.
set -eu
cd "$(dirname "$0")/.."
container=tagbible-resolution-test
docker start "$container" >/dev/null
until docker exec "$container" pg_isready -U postgres >/dev/null 2>&1; do sleep 1; done
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 -c 'drop schema if exists tagbible_ach cascade' >/tmp/steady45-drop.log 2>&1
sh tests/account-resolution-db.sh >/tmp/steady45-base.log 2>&1
node scripts/generate-achievements.cjs
for f in cloud/upgrade-achievements.sql tests/steady45-seed.sql cloud/upgrade-steady-45.sql tests/steady45-assert.sql cloud/upgrade-steady-45.sql; do
 docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < "$f" >/tmp/steady45-test.log 2>&1 || { cat /tmp/steady45-test.log; exit 1; }
done
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 <<'SQL' >/tmp/steady45-repeat.log 2>&1
do $$begin if (select count(*) from tagbible_ach.personal_awards where achievement_id='steady_21')<>3 then raise exception 'rerun revoked legitimate new awards';end if;end$$;
SQL
printf '%s\n' 'PASS steady45 SQL: full legacy recall and private backups, 44/45 boundary, preserved progress, interrupted chains, valid repair, future rejection, passive-sync guard, once-only new notifications, unrelated award retention and idempotent migration'
