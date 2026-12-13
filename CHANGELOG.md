# Changelog



## v5.1: accounts

- **Sign up and sign in with an email and password**, in place of the one shared `DASHBOARD_PASSWORD` (which is now ignored).
- **Each person sees only their own servers**, reports, simulations and AI key. Another person's server is "not found", never "forbidden".
- **The first account is the admin.** On this machine it needs nothing; from anywhere else it needs the setup code that's printed in the log (or set with `SETUP_CODE`). Servers, simulations and AI settings from an older version move to this first account.
- **Users page for admins:** open or close sign-ups (closed by default), add a person with a one-time password, reset a password, make or remove admins, and delete an account with everything it owns.
- **Account page:** change name, email and password, sign out everywhere, and delete your account.
- **Security:** scrypt password hashes; wrong email and wrong password give the same answer in the same time; 5 wrong tries per address and per account every 10 minutes; changing the password signs out other browsers; 12-hour sign-ins.
- Sign-in and sign-up pages have a show-password button and a strength meter. The demo signs in as a sample owner (`demo@example.com` / `sample-password-2026`).
- 16 new tests, including that one user can't open, change, delete, simulate or share another user's server.

## v5.0: soft glass

- New material: neumorphism for things you work with (cards, KPI tiles, buttons that press in, sunken inputs and tables), glass for things that float (sidebar, header, banners, toasts, assistant replies).
- Slow-drifting blue, orange and green light behind every page, so the glass has colour to frost.
- New home page: a raised risk dial whose ring fills to the sample server's break-in risk, its ports orbiting it (exposed ones pulse red), and glass cards that drift with the cursor. Below it are three start tiles and a live stats strip.
- New sign-in: one glass card in place of the split navy panel. `_hero.html` removed.
- All motion is off under reduced-motion. No new scripts or inline styles, so the CSP is unchanged.

## v4.0 (12 Dec 2026): service-desk redesign

- **A light service-desk app on every page**, modelled on the RTC Service Desk: navy sidebar (Monitor, Help,
  Account), a sticky header with breadcrumb, date and "Add server", a light workspace with white cards, and the
  orange / blue / green stripe. Inter text. The dark theme is gone.
- **Servers page rebuilt:** four KPI tiles (servers, dangers, warnings, login attacks), a table with grade, problems as
  badges, a score sparkline and last report, plus an "Add a server" card. Rows open the report.
- **Home and sign-in as a split screen:** navy panel with three features; white panel with three quick actions, a
  sample report and live stats.
- **Less text:** findings open to "What we found" and "Fix", with the background folded under "Why it matters";
  shorter report, Lab and simulation copy.
- **Lots of motion, all optional:** sliding sidebar and header, cards and rows rising in, number count-ups,
  drawing sparklines, popping ports, button ripples, glassy buttons near the cursor, a hex grid that glows under
  the cursor. Off with reduced motion.
- Removed Space Grotesk (only Inter and JetBrains Mono remain).


## v3.1 (12 Dec 2026): light, editorial redesign

- **Light by default**, modelled on a professional security firm's site: off-white `#f5f5f5` page, white cards on
  `#e4e4e6` hairlines with 16px corners, crimson `#ff1b41` as the single accent, Space Grotesk headlines, Inter text and
  small JetBrains Mono labels. Crimson primary buttons with a soft glow; white outlined secondary buttons.
- **Dark theme on a toggle** (moon button in the top bar), remembered per browser and applied before the page paints.
- **The home page follows the reference's structure:** a headline with one crimson phrase and two buttons beside a
  sample report on a soft crimson glow, a white stats band with monospace notes, two-by-two service cards, step and
  promise columns under thin rules with monospace labels, a simulated week, the Learn library and a "Shall we check
  your first server?" close.
- The cursor effects stay, retuned for light: the hex grid is faint ink, the cursor warms it crimson to coral with a
  soft glow, and buttons gather a glassy highlight as the cursor approaches. Sections fade up once as you scroll.
- Viewport corner marks, a two-line wordmark, a white footer.
- Fonts: Inter and Space Grotesk added (self-hosted, SIL OFL); Barlow and Schibsted Grotesk removed.
- Fixed leftovers from the old themes: the simulation page's big risk number was invisible, the Lab header had a
  yellow radar, preset cards had hazard stripes.


## v3.0 (12 Dec 2026): new design and the AI assistant

### New design
- **Glass over a hex field.** A night-blue theme for every page: a field of hexagons behind the content that the
  cursor lights with a teal-to-iris gradient, frosted-glass panels, and buttons that gather light as the cursor
  approaches. Pages arrive as glass condensing into focus; findings glide open. See docs/DESIGN.md.
- **A new home page** in the style of a professional security firm's site: a clear headline and two actions, a
  live sample report, a stats band (real numbers from your dashboard once it has reports), what it checks, how it
  works, a simulated week, the agent's promises, the Learn library and a closing call to action.
- New navigation (Servers, Simulation Lab, Assistant, Learn, Settings) and footer.
- **Fixes show only the fix:** the "How to fix it" section is now a **Fix** block with just the commands. The
  time estimate and the explanatory `# comments` are gone, and the Copy button copies clean commands. Safety
  warnings (such as SSH lockout) moved up, next to what was found. Learn pages show the real fix commands instead
  of a paragraph.
- Removed the 2.3 MB design kit the old home page used, and with it the home page's `style-src 'unsafe-inline'`
  exception: every page now has the same strict Content-Security-Policy. The static folder went from 2.8 MB to
  about 0.5 MB.

### AI assistant
- **Settings, then AI assistant:** choose Anthropic (Claude, default model `claude-sonnet-5-5`), OpenAI, Google
  Gemini, OpenRouter, or any OpenAI-compatible API (https, or http://localhost for a model on your own machine),
  paste your key, and press **Save and test**.
- The key is stored **encrypted** (HMAC-SHA256 stream cipher with encrypt-then-MAC, keyed from `SECRET_KEY`), is
  never sent back to the browser, and is only used for requests from the dashboard to the provider. Requests
  never follow redirects.
- **Assistant page:** a chat that can read one server's latest report (findings and fixes, with every IPv4 and
  IPv6 address removed; never SSH key fingerprints, logins or the token). Replies render Markdown safely (DOM
  nodes, never `innerHTML`), with Copy buttons on code.
- **Ask the assistant** on every finding opens the chat with a question about it.
- Limits: sign-in required, JSON only (so a cross-site form can't post), 12 questions a minute, size limits on
  the conversation.
- 17 new tests (`tests/test_assistant.py`): 205 in total, all passing.


## v2.3 (12 Dec 2026): security review fixes

### Fixed
- **Docker instructions allowed IP spoofing.** DEPLOY.md published gunicorn to the internet (`-p 8000:8000`)
  while setting `TRUST_PROXY=1`, so anyone could forge `X-Forwarded-For`: unlimited password guesses (the rate
  limit never triggered) and outside scans of any address. The example now binds to `127.0.0.1` behind a proxy,
  and DEPLOY.md, README and the Dockerfile explain when `TRUST_PROXY=1` is safe.
- **No password meant an open dashboard.** Without `DASHBOARD_PASSWORD` the dashboard now only answers requests
  from its own machine (the laptop demo still works); everyone else gets a page saying how to set a password.
- **Missing data looked like a safe server.** An empty report graded **A (98)** and passed the CI gate. Now a
  report missing a core part (SSH settings, open ports, firewall, accounts), with a part that failed, or with a
  rule that crashed, gets a "report is incomplete" warning and can't grade better than C. The gate fails it
  (unless `?allow_incomplete=1`), and `report.json` has `"complete": false`. An agent that didn't run as root
  now loses points instead of getting an unscored note.
- **Broken reports crashed the report page (HTTP 500).** Every report is cleaned on arrival
  (`rules.clean_facts`): each field the dashboard reads is set to the expected type, and pages read reports
  through `display_facts`. Template filters also handle missing values; this fixed a crash on any report without
  SSH attack data.
- **Public links gave away too much.** They now show the grade and the kinds of problems only. Details, fix
  commands, open ports, file paths, account and container names, outside-check specifics and the usernames bots
  tried (people sometimes type a password there) stay private.
- **The agent's token could leak.** The agent refuses plain `http://` to internet addresses (it's allowed for
  localhost and private networks, or with `SERVERSHIELD_ALLOW_HTTP=1`), and it never follows a redirect with the
  token.
- The install page put the token in a `printf` command, which lands in shell history. It now uses
  `--setup` (below), with a manual option that uses an editor.
- Removed dead code on the home page that ran database queries on every visit.
- Removed the UI kit's unused development pages and scripts (`_lab/`, `_hover-test.html`, `check.html`,
  `check.mjs`, `diagrams/lab.html`). Nothing linked to them, but they were served publicly.
- The install steps' layout broke when a step had more than three parts.

### Added
- **`--setup` for the agent:** `sudo python3 servershield_agent.py --setup https://your-dashboard` asks for the
  token at a hidden prompt, writes `/etc/servershield.env` with mode 600 (created that way, then moved into
  place), and sends a first report.
- **Agent checksum:** the install page shows the SHA-256 of the agent the dashboard serves, with a
  `sha256sum -c` command to check the download.
- **Alerts when an agent goes quiet:** a background check every 5 minutes sends one Discord/Slack alert when a
  server hasn't reported for 45 minutes (it may be down, or someone may have stopped the agent), and another when
  it reports again. The database makes sure only one gunicorn worker sends it.
- **Replace a server's token** (after a leak or a break-in): the old token stops working at once, and the install
  page waits for a report sent with the new one.
- **Delete a server** and everything stored about it, confirmed by typing its name.
- 26 new tests (`tests/test_hardening.py`): 188 in total, all passing.

### Not changed
- The Simulation Lab's model. Its odds are still hand-picked assumptions, and "serious break-in" still counts
  leaked secrets (a downloaded `.env`) as serious, so the student Flask preset shows 100% even with strong
  passwords. Consider leading with the "full control" figure, or citing sources for the odds.
- Break-in detection still trusts the server: an attacker with root can read the token and send clean
  reports. The new quiet-agent alert and token replacement help, but can't fully close this.
