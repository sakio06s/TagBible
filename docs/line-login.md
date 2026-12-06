# LINE login / existing-account linking

Production opts into LINE with `lineEnabled:true`; keep `authMode:google` to retain Google and hide the old OTP forms. Provider ID in the form is lowercase `line`; SDK uses `custom:line`. No client secret is shipped in the app. All personal/group access stays on Supabase auth.uid, including accounts without email; no migration or extra SQL is needed.

## Backend setup

- [LINE Console](https://developers.line.biz/console/): TagBible LINE Login channel, Web app, proper provider, callback `https://mddbzoagloktnwoszuvj.supabase.co/auth/v1/callback`.
- [Supabase providers](https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/auth/providers): manual OAuth2, identifier `line`, display `LINE`, issuer `https://access.line.me`, authorize `https://access.line.me/oauth2/v2.1/authorize`, token `https://api.line.me/oauth2/v2.1/token`, userinfo `https://api.line.me/oauth2/v2.1/userinfo`, JWKS `https://api.line.me/oauth2/v2.1/certs`, scopes **`openid,profile`**, Allow users without email on, PKCE on. ID/secret belong to the same channel. Identifier LINE uppercase fails the database's format check.
- In the providers page's authentication settings, enable **Allow manual linking**. Without it the Bind LINE action displays a setup message and preserves the current user/data. [Official linking guidance](https://supabase.com/docs/guides/auth/auth-identity-linking).
- [Redirect URLs](https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/auth/url-configuration): keep Site URL and allowed redirects at `https://tagbible.vercel.app/`.
- Test while LINE channel is Developing using the channel's admin/tester accounts; switch to Published after successful consent/return/device checks.

The manual OAuth2 provider retrieves the verified user profile from LINE's bearer-token userinfo endpoint (`sub`, name, picture); it does not use the OIDC ID token path. LINE web login may issue HS256 ID tokens while discovery advertises ES256; an OIDC provider can fail verification. Do not disable nonce/token verification as a workaround. A provider's type cannot be edited: if accidentally created as OIDC, resolve backend configuration before general release.

## Existing users

Use Google to sign into the original account → My Settings → Bind LINE → complete LINE consent. The official Supabase `linkIdentity` attaches the identity to the same user ID. The action never signs out or calls LINE sign-in instead. A LINE identity already belonging to another user is not merged; contact the administrator. No unlink control is introduced. No matching by display name/email is performed in the app.

New LINE users can sign in directly, set their app profile and join via the existing invitation flow. LINE email is not required and is not synthesized. Administrator rights are preserved by the existing private admin user ID, never granted simply because a LINE profile matches a name.

## Acceptance checks

1. Guest can see Google + LINE; LINE leads through custom:line with PKCE and clean app redirect.
2. Original Google user can bind LINE and retain user ID, private note, highlights, checkins and original group. Already-owned identity/disabled linking keep the same account.
3. Logout, sign back in with LINE in the same browser and a second browser; verify original data/group and no extra account. The initial LINE channel admin is the safest first check.
4. New LINE account without email can create profile, join, share and sync independently. It never sees the first user's private data.
5. Cancel authorization, close the login dialog during a held response, or sign out during a held linking response; no stale redirect/data reset.
6. On-device iPhone Safari, Android Chrome and LINE in-app handoff must be checked with live consent. Fixtures prove SDK routing and account logic, not the live provider's channel status or secret.

Diagnostic links: [Auth logs](https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/logs/auth-logs), [Auth users](https://supabase.com/dashboard/project/mddbzoagloktnwoszuvj/auth/users). Share sanitized error code/message only; no tokens or channel secret. The deployed provider readiness check can prove redirect-to-LINE but cannot prove successful token exchange without a real user's consent.
