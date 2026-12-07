#!/bin/sh
# Disposable Docker-only database. Never accepts a production database URL.
set -eu
cd "$(dirname "$0")/.."
container=tagbible-resolution-test
if ! docker inspect "$container" >/dev/null 2>&1; then
 docker run --name "$container" --network none -e POSTGRES_HOST_AUTH_METHOD=trust -d postgres:17-alpine >/dev/null
fi
until docker exec "$container" pg_isready -U postgres >/dev/null 2>&1; do sleep 1; done
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 -c 'drop schema if exists tagbible_account_private cascade;' >/dev/null
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < tests/maintenance-seed.sql >/dev/null
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < cloud/schema.sql >/dev/null
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < cloud/groups.sql >/dev/null
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 <<'SQL' >/dev/null
do $$begin if not exists(select 1 from pg_roles where rolname='service_role') then create role service_role nologin;end if;end$$;
create table public.eyebible_app_admins(user_id uuid primary key references auth.users(id) on delete cascade);
create table public.eyebible_feedback(id uuid primary key,provided_by uuid references auth.users(id) on delete set null,sender_name text,message text);
create table public.eyebible_feedback_reads(admin_id uuid references public.eyebible_app_admins(user_id) on delete cascade,report_id uuid references public.eyebible_feedback(id) on delete cascade,primary key(admin_id,report_id));
SQL
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < cloud/upgrade-account-resolution.sql >/dev/null
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < cloud/upgrade-account-resolution.sql >/dev/null
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < tests/account-resolution-normal.sql
docker exec -i "$container" psql -U postgres -v ON_ERROR_STOP=1 < tests/account-resolution.sql
printf '%s\n' 'PASS disposable SQL: service-only proofs, stale/expired previews, exact choice, protected roles, preserved keeper/other authors, quarantine and staged retries'
