# NFL Sunday Desk — what it is and how it's built

Single-file dashboard (`index.html`, no build step) hosted at https://bhambribrendan.github.io/nfl-desk/ (GitHub repo `bhambribrendan/nfl-desk`, branch `main`, Pages serves the root). Publishing = commit the new `index.html` to `main`; Pages rebuilds in a minute or two. This spec lives in the repo at `claude/nfl-sunday-desk-spec.md`.

## Edit workflow
Brendan reviews on iPhone and sends edits. For each: change `index.html`, run `node --check` on the inline script, push straight to `main` (no PR) so he can reload. Record any decision worth keeping in this doc in the same push.

## Goal
Keep Brendan informed on the NFL and his fantasy teams when he can't watch RedZone or the games: every play, big plays, fantasy scores, player updates (injuries), and game status. Mostly used on iPhone (Safari / home-screen web app), sometimes on a Mac. Not a trend or analytics tool — that was tried and removed; the focus is live awareness.

## Brendan's setup
- Sleeper username `brendanbhambri`; three leagues: Bud Ice Invitational (½ PPR), No Fun League (PPR), Dynasty LFG (PPR). "My players" = his starters across all three. Chicago time.
- ESPN league (FIG Fantasy Football, id 29115116, team 6, PPR) is private; it can be added only once the commissioner makes it public. Yahoo would need an OAuth companion script. No alerts/push notifications for now.
- Opponents' players are never shown as "mine": ★ My players = my starters only (Plays and Updates). Opponent starters' TD / 20+ / turnover plays still appear in Updates → Everything, labeled "Opponent's player" with a red bar; player chips are just photo + name (+ points) and use three colors: green = my starter, red = opponent's starter, gray = neither.
- Ownership colors are app-wide (`ownKind(id)` → 'me' | 'opp' | ''): chips are green / red / gray; in lists and tables (Top scorers, leaderboard, box score, game-card leaders, drawer injuries, profile sheet) the name is green or red and the photo gets a 2px green or red ring (`o-me/o-opp` on the img, `n-me/n-opp` on the name). No ★ markers. Matchup rows ring the photos only. The game drawer's All plays tab shows the same point chips as Plays. In Updates, opponent plays get a red stripe (his call, even though injury items also use red stripes).
- Decisions he's made along the way: keep Top scorers panel; big-plays feed stays a single column (order matters); red zone is red, not green; projections use each league's own scoring; player photos and team logos everywhere; state (tab, filters, username) must survive refresh; no re-render while typing in the username box.

## Tabs (Nov 2026 remodel)
- **Games** — ESPN-style grid (live / upcoming / final), win-probability bar, leaders, my-player chips; matchup strip for all three Sleeper leagues on top. Tap a game for the detail drawer (summary, box score with fantasy points, all plays, injuries).
- **Plays** — one tab with a Big plays / All plays segmented control and a ★ My players filter. Big plays = TD, FG, turnover, 20+ yds, injury, red zone. Filter chips are opt-in: nothing selected (the "All" chip) shows every big play; tapping a type shows only that type, tapping more adds them; tapping All clears. Saved in `ui.pf`. All plays = every play with a mini field graphic and down & distance. Every play card shows a chip (photo, name, points from that play) for each fantasy-relevant player on it — rusher, passer, receiver/target, kicker, fumbler — parsed from ESPN's play text (`playFantasy`/`playChips`, names matched to Sleeper players on the two teams by initial + last name). Points follow the Top scorers ½ PPR / PPR toggle (`S.topKey`). Chips show only photo, name and points (no "Yours" / league labels); Updates reuses the same chips for play items. Top scorers panel (position + ½ PPR/PPR toggles) sits beside the feed; on phone it's a Feed / Top scorers segment.
- **Fantasy** — head-to-head matchup per league (Sleeper-style rows: slot pill in the center; each side has photo, points + projection, name, pos · team vs opp, game status, stat line all inside its own block; on phone the block stacks with photo and points on top and short names like "T. Lawrence"; bench shown as paired BN rows in the same layout, sorted by points) with live projections and win-probability pill, all matchups (tap to open), PPR leaderboard, player profile sheet with game logs by season.
- **Updates** — in-game injuries and returns parsed from the play-by-play, ESPN injury-report status changes (diffed every 10 min, logged in localStorage), and TD / 20+ / turnover plays by my starters or my opponents' starters. Everything / ★ My players switch; red badge on the tab counts unseen items.

Removed in the remodel: Usage/trend tab, trade targets, weekly recap, nflverse overlay (`nflverse_2026.js` deleted from the repo, Nov 28 2026).

## Data
- ESPN site API (`site.api.espn.com/apis/site/v2/sports/football/nfl/...`): scoreboard polled every 6 s; per-game `summary?event=ID` fetched only when the scoreboard's last play changes (90 s fallback); `injuries` every 10 min. All CORS-open.
- Sleeper (`api.sleeper.app/v1`, stats/projections on `api.sleeper.com`): user → leagues → rosters/users/matchups every 30 s; live stats + projections per week; player profiles on demand. Scoring key per league from `scoring_settings.rec` (1 → PPR, 0.5 → ½ PPR, else standard).
- Live projection = actual + projection × share of game remaining.
- Images: Sleeper headshots `sleepercdn.com/content/nfl/players/thumb/{id}.jpg`, team logos `a.espncdn.com/i/teamlogos/nfl/500/{abbr}.png` (WAS→WSH).
- Polling pauses when the tab is hidden; ESPN's own ingest lag (~35–45 s) is the floor for play latency.

## Design (Apple HIG pass, Nov 2026)
- Semantic light + dark palette following `prefers-color-scheme` (no in-app toggle): grouped backgrounds #F2F2F7/#000, cards #FFF/#1C1C1E, label tiers tuned to ≥4.5:1.
- Tint: system indigo. Fixed meanings — red = live and scoring (TD/RZ/safety), orange = field goal, purple = turnover, blue = 20+ yards, green = mine/points, label-inverse = injury. Exception Brendan chose: player chips use red for an opponent's starter.
- System SF type stack; phone scale 17/15/13/12 (11 min), desktop 14/13/12/11. Scores and fantasy points in SF Rounded (`ui-rounded`) with tabular numerals — the one signature element.
- Phone: large title per view, bottom tab bar with icons + badges, inset-grouped lists, segmented controls, bottom sheets with a grabber, 44pt controls, safe-area padding. Desktop: toolbar with centered segmented view switcher.
- Selected filter chips and league tabs use the soft tint (accent-soft fill, accent text), not a solid fill. Play and update cards put tags on their own row above the text. Phone Refresh is a 44pt round icon button.
- All CSS is in the single `<style>` block at the top of `index.html`; tokens live in `:root` (light) and the `prefers-color-scheme: dark` block; the phone layout is the `@media (max-width:700px)` section at the end.

## Code map (inside `index.html`)
State object `S`; `getJSON`; `loadGames/normGame/normSummary`; `classifyPlay/buildPlays`; `loadSleeper/buildMine`; `refreshGames/refreshSleeper/schedule`; `render` (with `keepScroll`, `typing()` guard, `saveUI/restoreUI`); `renderGames/gameCard/matchupStrip`; `renderPlays/topScorers/shortPlay/playFantasy/playChips/renderAllPlaysInto/fieldViz/bigPlay/involved`; `loadInjuries/updatesList/renderUpdates`; `renderFantasy/h2h/prow/statLine`; `openMatchup/renderModal`; `openProfile/renderProfile`; `openGame/renderDetail`; `syncTabs` sets the active tab and the phone large title.

## Testing
As of Nov 28 2026 the cloud sandbox's network blocks ESPN and Sleeper entirely (proxy 403), so curl can't feed the page either. Instead, load the page with all non-file requests aborted, then inject mock state into `S` (players, `sleeper.data` league/rosters/users/matchups, `statsById`/`projById`, `games`, `plays`) via `page.evaluate` and call `render()`; mock games need `period`/`clockSec` or live projections show NaN. If network access is restored, the curl approach below still applies.
Headless Chromium can't reach the APIs directly in the cloud sandbox; use Playwright with a `page.route` handler that fulfils ESPN/Sleeper requests via `curl` (default curl user agent — `-A Mozilla` makes ESPN return HTML), abort `espncdn`/`sleepercdn` image hosts, and seed `localStorage.slp_user`. Run the JS through `node --check` after edits; screenshot desktop (1400 px) and iPhone 14 in both color schemes.

## Persistence (localStorage)
`slp_user`, `slp_league`, `ui` (view, filters, sort, seen plays), `topKey`, `pmode`, `injsnap`/`injlog`, `updSeen`, `slp_players` cache.
