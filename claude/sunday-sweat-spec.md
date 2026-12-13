# Sunday Sweat — live bet tracker (`/sweat/`)

Single-file page at `sweat/index.html`, served at `/nfl-desk/sweat/`. Separate from Sunday Desk: nothing links to it and it shares no code or storage keys with `index.html`.

## Privacy rule (do not break)
**No bets, stakes, payouts or slip codes are ever committed to this repo.** The page is only an engine. A slip is loaded by pasting a private code (generated in chat from the sportsbook screen recording) into the page; it is stored in that browser's `localStorage` (`sweat.*`) and nowhere else. The page carries `noindex`.

## How it works
- Polls ESPN from the browser every 15 s: `scoreboard?seasontype=<st>&week=<wk>` each cycle, plus `summary?event=<id>` for in-progress games that have player legs (skipped when that game's clock/score/last play hasn't moved, but never staler than ~30 s). Paused while the tab is hidden.
- Grades each unique leg from the feed (yards, TDs incl. scoring plays, moneyline, spread, totals), then each bet. Tapping a leg opens a sheet to override (Auto / Hit / Dead / Void).
- Views: Bets (ladder module for 3+ singles on one player's stat), Games, Players, Sweat (one leg away, red zone, live legs, feed), Grid (bets × games).
- Alerts: full-screen takeover on hit / bust / cash, toasts for scores and red zone, WebAudio sounds after the ♪ button is tapped.
- Deploy: stamp `const BUILD='<UTC timestamp>'` in `sweat/index.html` and push to `main`. Open copies check every 90 s and reload into the new build.

## Slip code format
`SWEAT1.<base64 JSON>` or `SWEATZ.<base64 of raw-deflated JSON>`. JSON:
`{v:1,id,title,sub,st,wk,games:[{id,a,h,t}],players:{key:{id,n,t,no,pos,g,en?}},legs:{key:{ty,p?,n?,tm?,ln?,side?,g?}},bets:[{id,nm,kind,odds,was?,boost?,stake,pay,placed,legs:[[legKey,odds|null,sgpLabel?]]}]}`
- `id`s are ESPN event / athlete ids; team abbreviations are ESPN's (e.g. `WSH`). `en` = ESPN display name when it differs from the sportsbook's.
- `ty`: `rec` | `rush` | `rr` (rush+rec yards) | `td` (n = how many) for player legs; `ml` | `sp` (ln) | `ou` (side `o`/`u`, ln) for game legs.
