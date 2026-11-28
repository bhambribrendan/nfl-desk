# NFL Sunday Desk — what it is and how it's built

Single-file dashboard (`index.html`, no build step) hosted at https://bhambribrendan.github.io/nfl-desk/ (GitHub repo `bhambribrendan/nfl-desk`, branch `main`, Pages serves the root). Publishing = commit the new `index.html` to `main`; Pages rebuilds in a minute or two. This spec lives in the repo at `claude/nfl-sunday-desk-spec.md`.

## Edit workflow
Brendan reviews on iPhone and sends edits. For each: change `index.html`, run `node --check` on the inline script, push straight to `main` (no PR) so he can reload. Record any decision worth keeping in this doc in the same push.

## Goal
Keep Brendan informed on the NFL and his fantasy teams when he can't watch RedZone or the games: every play, big plays, fantasy scores, player updates (injuries), and game status. Mostly used on iPhone (Safari / home-screen web app), sometimes on a Mac. Not a trend or analytics tool — that was tried and removed; the focus is live awareness.

## Brendan's setup
- Sleeper username `brendanbhambri`; three leagues: Bud Ice Invitational (½ PPR), No Fun League (PPR), Dynasty LFG (PPR). "My players" = his starters across all three. Chicago time.
- ESPN league (FIG Fantasy Football, id 29115116, team 6, PPR) is private; it can be added only once the commissioner makes it public. Yahoo would need an OAuth companion script. No alerts/push notifications for now.
- Opponents' players are never shown as "mine": ★ My players = my starters only. Player chips are just photo + name (+ points) and use three colors: green = my starter, red = opponent's starter, gray = neither.
- Ownership colors are app-wide (`ownKind(id)` → 'me' | 'opp' | ''): chips are green / red / gray; in lists and tables (Top scorers, leaderboard, box score, game-card leaders, drawer injuries, profile sheet) the name is green or red and the photo gets a 2px green or red ring (`o-me/o-opp` on the img, `n-me/n-opp` on the name). No ★ markers. Matchup rows ring the photos only. The game drawer's All plays tab shows the same point chips as Plays.
- Decisions he's made along the way: keep Top scorers panel; big-plays feed stays a single column (order matters); red zone is red, not green; projections use each league's own scoring; player photos and team logos everywhere; state (tab, filters, username) must survive refresh; no re-render while typing in the username box.

## Views (Nov 28 2026 redesign, Apple Sports-inspired)
Navigation is a glass pill in the top-right (shows the current view's icon + name, red dot when there are unseen plays) that springs open into a menu: Games / Plays / Fantasy, then his three leagues (jump to Fantasy on that league), then a footer with update status, Auto toggle and Refresh. No bottom tab bar. Large title "Sunday Desk" + week on the left.
- **Games** — "My matchups" cards on top, then a Final / Live / Upcoming segmented control (defaults to Live if any game is live, else Upcoming), then one glass module per date with Apple-style rows: away logo + name, score (or record pre-game), center time/clock with down & distance or spread, home score, home logo. White dot before the team name = possession. My/opponent player chips under a row. Tap a row → game sheet: a card that springs up from the bottom (the page behind scales down and dims) washed in the two teams' colors (`tc()` picks a team's alternate color when its main one is near-black). Hero = big logos, names, records, score or kickoff time, TV. Then modules: live situation + last play + win-probability bar in team colors (live), betting odds (pre-game), and a Summary / Box score / Plays / Injuries segmented control. Swipe sideways to page through the games in the current Final/Live/Upcoming list (scroll-snap pager; only the visible game renders its full detail). Scrolling a game past the hero shows a compact sticky bar (logos, score, clock, ×). Drag down from the top to dismiss (touch handler in `sheetGestures`), or tap ×.
- **Plays** — one tab with a Big plays / All plays segmented control and a ★ My players filter. Big plays = TD, FG, turnover, 20+ yds, injury, red zone. Filter chips are opt-in: nothing selected (the "All" chip) shows every big play; tapping a type shows only that type, tapping more adds them; tapping All clears. Saved in `ui.pf`. All plays = every play with a mini field graphic and down & distance. Every play card shows a chip (photo, name, points from that play) for each fantasy-relevant player on it — rusher, passer, receiver/target, kicker, fumbler — parsed from ESPN's play text (`playFantasy`/`playChips`, names matched to Sleeper players on the two teams by initial + last name). Points follow the Top scorers ½ PPR / PPR toggle (`S.topKey`). Chips show only photo, name and points. Top scorers panel (position + ½ PPR/PPR toggles) sits beside the feed; on phone it's a Feed / Top scorers segment.
- **Fantasy** — head-to-head matchup per league (Sleeper-style rows: slot pill in the center; each side has photo, points + projection, name, pos · team vs opp, game status, stat line all inside its own block; on phone the block stacks with photo and points on top and short names like "T. Lawrence"; bench shown as paired BN rows in the same layout, sorted by points), then **Injury news** (replaces the old Updates tab): my and my opponents' starters currently on ESPN's injury report (status pill), then "Latest" — injury-report status changes (diffed every 10 min, logged in localStorage) and in-game injuries/returns from the play-by-play, for those players only. Then all matchups (tap to open), PPR leaderboard, player profile sheet with game logs by season.

Removed: Updates tab (Nov 28 2026, folded into Fantasy → Injury news), Usage/trend tab, trade targets, weekly recap, nflverse overlay (`nflverse_2026.js` deleted).

## Data
- ESPN site API (`site.api.espn.com/apis/site/v2/sports/football/nfl/...`): scoreboard polled every 6 s; per-game `summary?event=ID` fetched only when the scoreboard's last play changes (90 s fallback); `injuries` every 10 min. All CORS-open.
- Sleeper (`api.sleeper.app/v1`, stats/projections on `api.sleeper.com`): user → leagues → rosters/users/matchups every 30 s; live stats + projections per week; player profiles on demand. Scoring key per league from `scoring_settings.rec` (1 → PPR, 0.5 → ½ PPR, else standard).
- Live projection = actual + projection × share of game remaining.
- Images: Sleeper headshots `sleepercdn.com/content/nfl/players/thumb/{id}.jpg`, team logos `a.espncdn.com/i/teamlogos/nfl/500/{abbr}.png` (WAS→WSH).
- Polling pauses when the tab is hidden; ESPN's own ingest lag (~35–45 s) is the floor for play latency.

## Design (Nov 28 2026: Apple Sports look, dark only)
- Reference: the Apple Sports iPhone app (Brendan's screen recordings). Dark only — no light mode.
- Background is a full-screen gradient that follows context, set by `body[data-ctx]` (`setCtx`): Games = navy, Plays = violet, Fantasy = teal; the game sheet uses the two teams' colors. `--c1/--c2` are registered with `@property` so the colors cross-fade.
- Content sits in rounded "modules" (`--mod`, 22px radius, hairline highlight). Content cards are translucent but not backdrop-blurred (over a smooth gradient blur looks the same and costs scroll performance); blur is reserved for the header when scrolled, the menu pill and menu, and sheets.
- Motion: spring easing via CSS `linear()` (`--spring`), used for the menu open/close.
- Selected segmented/chip states are white-on-glass, not the old indigo tint.
- Semantic tag colors keep fixed meanings: red = live and scoring (TD/RZ/safety), orange = field goal, purple = turnover, blue = 20+ yards. Ownership colors are app-wide and tuned for the dark gradients: `--mine` #4CDE7A (green), `--opp` #FF8A7A (coral-red), plain white/gray = neither. Used for chips, photo rings and names.
- System SF type stack; scores and fantasy points in SF Rounded (`ui-rounded`) with tabular numerals. 44pt touch targets on phone, safe-area padding.
- All CSS is in the single `<style>` block; the redesign lives in the "Sports skin" section at the end of it, which overrides the older component rules above it.
- Rendering: views update in place with idiomorph (`put(el, html)`, `vendor/idiomorph.min.js`, 0.8.0, BSD-0, committed to the repo — no CDN), so the 6 s polling doesn't reset scroll, menus or animations. Wire handlers with `.onclick=` (not `addEventListener`) inside render functions, since morphed elements persist.

## Code map (inside `index.html`)
State object `S`; `getJSON`; `loadGames/normGame/normSummary`; `classifyPlay/buildPlays`; `loadSleeper/buildMine`; `refreshGames/refreshSleeper/schedule`; `render` (with `keepScroll`, `typing()` guard, `saveUI/restoreUI`); `renderGames/gameRow/gameSeg/matchupStrip`; `renderPlays/topScorers/shortPlay/playFantasy/playChips/renderAllPlaysInto/fieldViz/bigPlay/involved`; `loadInjuries/injuryNews`; `renderFantasy/h2h/prow/statLine`; `openMatchup/renderModal`; `openProfile/renderProfile`; `openGame/closeGame/renderDetail/gamePage/detailBody/sheetList/tc`; `syncTabs` sets the active view, the menu pill and the background context; `menu(open)` toggles the menu; `renderMenuLeagues` fills its league list.

## Testing
As of Nov 28 2026 the cloud sandbox's network blocks ESPN and Sleeper entirely (proxy 403), so curl can't feed the page either. Instead, load the page with all non-file requests aborted, then inject mock state into `S` (players, `sleeper.data` league/rosters/users/matchups, `statsById`/`projById`, `games`, `plays`) via `page.evaluate` and call `render()`; mock games need `period`/`clockSec` or live projections show NaN. If network access is restored, the curl approach below still applies.
Headless Chromium can't reach the APIs directly in the cloud sandbox; use Playwright with a `page.route` handler that fulfils ESPN/Sleeper requests via `curl` (default curl user agent — `-A Mozilla` makes ESPN return HTML), abort `espncdn`/`sleepercdn` image hosts, and seed `localStorage.slp_user`. Run the JS through `node --check` after edits; screenshot desktop (1400 px) and iPhone 14 in both color schemes.

## Persistence (localStorage)
`slp_user`, `slp_league`, `ui` (view, play filters `pf`, sort, seen plays), `topKey`, `pmode`, `injsnap`/`injlog`, `slp_players` cache.
