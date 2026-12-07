# Account resolution disabled (v0.19.1)

The keep-one/delete-one flow has been retired at the owner’s request. Google and LINE sign in independently; no account binding, merging, transfer or account-deletion flow is available.

The HTTP endpoint returns 410 feature_disabled for all methods/actions even if a server key remains configured. It makes no upstream requests. Old OAuth callback and frontend resolver assets are inert; temporary verification credentials are cleared without changing cloud records. Existing linked identities are not split or deleted.

Do not apply earlier activation instructions. No new SQL is required. Keep the repaired retirement guard installed to prevent previously retired identities from restoring data. Disable Allow manual linking in [Supabase provider settings](https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/auth/providers) to prevent previously cached clients from linking identities. Keep Google and custom LINE providers enabled.

Current acceptance tests: tests/line-auth.cjs and tests/account-resolution-api.cjs. The isolated DB/race suites remain regression tests for previously installed retirement protection; they never target production.
