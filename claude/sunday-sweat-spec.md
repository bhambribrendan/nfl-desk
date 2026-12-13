# Sunday Sweat — live bet tracker (`/sweat/`)

Single-file page at `sweat/index.html`, served at `/nfl-desk/sweat/`. Separate from Sunday Desk: nothing links to it and it shares no code or storage keys with `index.html`.

## Where the bets live (changed Dec 13 2026)
Brendan first wanted no bets in this public repo, so slips loaded from a pasted private code. Later the same day he chose convenience over privacy, knowing the bets become readable by anyone with the link or the repo: **the current slip is now built into `sweat/index.html` as `const BAKED = {…}`** and shows with no code. To change slates, replace `BAKED` (new `id`); a new built-in slip takes over once on each device. Pasting a `SWEAT…` code (menu → Load a different slip) still works and stays on that device only. Don't put a slip anywhere else in the repo. The page carries `noindex`.

## How it works
- Polls ESPN from the browser every 15 s: `scoreboard?seasontype=<st>&week=<wk>` each cycle, plus `summary?event=<id>` for in-progress games that have player legs (skipped when that game's clock/score/last play hasn't moved, but never staler than ~30 s). Paused while the tab is hidden.
- Grades each unique leg from the feed (yards, TDs incl. scoring plays, moneyline, spread, totals), then each bet. Tapping a leg opens a sheet to override (Auto / Hit / Dead / Void).
- Views: Bets (ladder module for 3+ singles on one player's stat), Games, Players, Sweat (one leg away, red zone, live legs, feed), Grid (bets × games).
- Looks (Dec 13 2026): six switchable skins — Broadcast (default), Neon, Jumbotron, Paper Ticket, Clean, Terminal — picked in the ≡ menu or by tapping the logo; saved per device in `sweat.look`. Each is a `[data-look=…]` block of CSS variables plus overrides at the end of the stylesheet; the five alternates also set `data-wide` (smaller sizes for normal-width fonts) and `data-flat` (no slanted clip-paths). Fonts for a look load only when it is first selected.
- Notifications (Dec 13 2026): only things that change one of his legs or bets — hit, bust, cash — plus the red-zone heads-up for his own touchdown legs. No pop-ups or feed lines for plain score changes.
- Removed Dec 13 2026 at Brendan's request: the bottom scores ticker and the refresh progress bar. Don't bring them back.
- Alerts: full-screen takeover on hit / bust / cash, toasts for scores and red zone, WebAudio sounds after the ♪ button is tapped.
- Deploy: stamp `const BUILD='<UTC timestamp>'` in `sweat/index.html` and push to `main`. Open copies check every 90 s and reload into the new build.

## Slip code format
`SWEAT1.<base64 JSON>` or `SWEATZ.<base64 of raw-deflated JSON>`. JSON:
`{v:1,id,title,sub,st,wk,games:[{id,a,h,t}],players:{key:{id,n,t,no,pos,g,en?}},legs:{key:{ty,p?,n?,tm?,ln?,side?,g?}},bets:[{id,nm,kind,odds,was?,boost?,stake,pay,placed,legs:[[legKey,odds|null,sgpLabel?]]}]}`
- `id`s are ESPN event / athlete ids; team abbreviations are ESPN's (e.g. `WSH`). `en` = ESPN display name when it differs from the sportsbook's.
- `ty`: `rec` | `rush` | `rr` (rush+rec yards) | `td` (n = how many) for player legs; `ml` | `sp` (ln) | `ou` (side `o`/`u`, ln) for game legs.
