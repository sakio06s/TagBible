# Daily progress recovery

The Dec 1 Taipei incident reproduces with production/latest and canonical main still Nov 30 while the unmodified source importer resolves Dec 1 successfully. GitHub has no scheduled executions since Nov 30 11:46 UTC. Refresh cannot repair missing server data.

Keep scheduled immutable JSON publication; additionally recover on demand when today's static/canonical reading is absent. A same-origin Python endpoint reuses the existing validated official/YouTube parser, checks canonical publication first, and selects verses from a bundled pinned CUV corpus (no third-party Bible download per request). Only today may be resolved live; historical data never comes from today's page. Fixed source URLs, limits/timeouts, strict date/reference checks, short success caching, no failure caching. Canonical publication wins when present. Existing annotation snapshots and date boundaries stay unchanged.

The browser uses static files first, canonical API second, live recovery third, then a dated latest fallback. While today's reading is missing it retries with bounded backoff only when visible; a completed daily reading stops retries. Preserve drafts and require the existing safe replacement gate.

Approaches considered: more cron runs alone retain the failure; client-side scraping needs CORS and transfers source parsing to every device; server recovery keeps validation centralized and removes cron/deployment as the availability prerequisite. No paid services, secrets or database migrations.

No absolute uptime guarantee: both progress sources and hosting can fail. Do not relabel stale content as today. Scheduled durable publication remains necessary for shared history; on-demand data is also retained in existing personal reading snapshots.
