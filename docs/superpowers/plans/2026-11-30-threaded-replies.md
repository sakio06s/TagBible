# Threaded Replies Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement sequentially; one independent review before release.

**Goal:** Reliable mobile reply composition, denser feed, durable reply threads and 30 avatars.
**Architecture:** VisualViewport helper plus scoped CSS; additive reply-parent schema/write/page functions; existing group controller renders an ordered, depth-capped conversation and preserves target drafts.
**Tech Stack:** Vanilla JS/CSS, PostgreSQL/Supabase RPC, Playwright Chromium/WebKit.
**Spec:** docs/superpowers/specs/2026-11-30-threaded-replies.md

## Global Constraints
- Feed whitespace/text line spacing 20% denser; preserve message font sizes/action touch heights. Input font 16px for Safari.
- 30 distinct avatar choices. Only current group members can reply to active replies of the same post.
- Account/group cleanup, existing permissions, unread/pinning, >100 reply pages and export remain correct.

## Review Focus
- Keyboard resize/pan, narrow/landscape viewport and focusout before tapping Send.
- Missing/deleted targets, cross-post/group links, idempotent retries and immutable parent relationships.
- Orphaned/deep replies and pagination with a newly sent reply beyond the preview.
- Draft/target leakage on account/group change or reply target deletion during typing.
- Old database protocol, archive/export metadata and existing owner-only edit/Amen behavior.

### Task 1
- [x] Reproduce input font/visible-frame failure; implement viewport helper, scoped density and avatars; test narrow mobile and 30 choices.
### Task 2
- [x] Write/run failing PostgreSQL thread tests; add parent relationship and guarded write/page/payload migration; verify permissions, retries, deleted targets and pagination.
### Task 3
- [x] Add reply target controls and bounded tree rendering, preserve drafts and show new replies beyond preview; update export context. Test existing group/edit/export flows, actual RPC wrapper, independent review and publish. Provide direct SQL links for activation.


## Verification and review

- Reproduced 18-versus-30 avatar and 14px Safari-zoom-risk failures before the UI changes. Keyboard fixtures pass at 320/390px with shrink/pan, focusout and draft preservation.
- PostgreSQL migration and transactional permissions/pagination fixtures pass; migration reruns without losing data.
- Independent review found no critical/important issues. One minor archive own-reply visibility gap was reproduced by a failing assertion, fixed with scope-aware own-reply preservation, and covered by the threaded UI regression. Archive tests allow already-loaded pages after this fix. A later regression also caught stale same-day archive data after a feed deletion; archive cache reuse now checks its mutation version.
- Existing interface, group, edit, login-mobile, export-core and actual RPC forwarding regressions pass. Final release checks recorded with the commit.
- Production database activation is a manual step: no privileged Supabase connection was available. UI and migration publication do not imply production SQL installation.
