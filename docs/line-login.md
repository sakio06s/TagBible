# Independent Google and LINE login (v0.19.1)

Google and custom:line remain enabled for sign-in. No linkIdentity, account selection, data transfer or auth-user deletion is offered. Each distinct Supabase UID retains its own notes, checkins and membership. Existing already-linked identities are left intact; this release does not split or delete them. LINE requests openid profile only, without email, and preserves automatic app-login preference. The OS/browser controls whether LINE opens.

In [Supabase provider settings](https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/auth/providers), disable **Allow manual linking** to reject attempts from previously cached clients. Keep Google and custom LINE providers enabled. Do not delete existing users or identities.

No SQL is required for this release. Existing retirement guards remain installed to protect previously retired UIDs. The old account-resolution HTTP endpoint returns 410 for every method and action without contacting Supabase. Its old callback is inert and discards only temporary sessionStorage verification credentials.

Validation: tests/line-auth.cjs (Chromium/WebKit), tests/google-login.cjs, tests/cloud-devices.cjs, tests/account-resolution-api.cjs.
