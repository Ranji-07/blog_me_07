# Project Map (read this first)

A rough map of the portfolio, so you don't need to reread every file and screen each time.
**Update it after every change**: when you add, remove, rename or move a file, a section or a behaviour, edit the matching line here in the same change. Bump "Last updated" at the bottom.

---

## 1. What this repo is

| Part | Path | What it does | Runs where |
|---|---|---|---|
| Public site | `frontend/` | Flutter web, one long scrolling page. Content comes from `frontend/config/portfolio.json` (bundled, no backend calls). | GitHub Pages `https://ranji-07.github.io/blog_me_07/` (base href `/blog_me_07/`) |
| Showcase page | `frontend/web/showcase/aws-eks-cicd/index.html` | Plain HTML/CSS/JS case study. 16 screenshots in auto-scroll strips + lightbox. Full screenshots use `height: auto` and `object-fit: contain`; `og:image` is absolute. | Same Pages site, `/showcase/aws-eks-cicd/` |
| Backend | `backend/` | FastAPI CMS, admin, email outbox, analytics. **Not used by the public site.** Production disables docs; `/metrics` needs admin auth; SVG uploads are rejected and served SVGs get a restrictive CSP. | Local only (`start-local.bat`, port 8000) |
| Deploy | `.github/workflows/deploy-static.yml` | On push to `main` (frontend changes): `flutter pub get`, `analyze`, `test`, build, copy `index.html` to `404.html`, deploy. Flutter pinned to 3.35.4, pub cache on. | GitHub Actions |
| Notes | `plan.md` (gitignored), `docs/PROJECT_STATUS.md`, `docs/testing/*`, `test_discussion.md` | Task list, status, test reports | n/a |

Work branch: `ranjith`. Deploys only happen from `main`.

---

## 2. UI screen map (top to bottom of the page)

The whole site is `AppShell` (`frontend/lib/core/app_shell.dart`): one `SingleChildScrollView` with 4 sections plus floating pieces on top.

| # | Section on screen | Main file | Pieces inside (files) | Content key in portfolio.json |
|---|---|---|---|---|
| 1 | **Landing / hero**: photo, name, typing role, Explore / View Projects, Resume | `screens/landing_page.dart` (193 lines) | Split into `screens/widgets/landing/`: background, content/model, entrance, layout, identity, typewriter, buttons, skeleton. Social code starts at `common/social/social_links.dart` (373 lines), with dialog/button/footer parts beside it. | `about` (name, roles, portrait_url, hero_background_asset = `assets/hero_portrait.jpg`, resume) |
| 2 | **About**: intro + Read more, Core stack, skills | `screens/about_page.dart` | Read more panel `widgets/about/about_floating_panel.dart` + controller; desktop `core_stack_icons.dart`; mobile `core_stack_honeycomb.dart` with compact natural-height layout; skills terminal/card stack/summary; `technology_icon.dart` keeps GitHub light when selected. | `about.about_me`, `about.skill_categories` |
| 3 | **Journey + Work**: timeline, then Projects and any published Blog terminal | `screens/journey_page.dart` | Timeline: `widgets/work/work_timeline_section.dart` → `widgets/journey_timeline.dart` + `widgets/journey/`. Cards are near-opaque with scrollbar/fade; strip edges fade; current role's full label sits below its node. Node sliding is retained by owner choice. Work: `work_workspace_section.dart` and `widgets/work/projects/`; planned blog entries are filtered out and an empty blog panel is hidden. | `journey.events`, `projects.projects`, `blog.entries` |
| 4 | **Contact**: copy, Open to Work, social, resume | `screens/contact_page.dart` | `common/layout/contact_layout.dart` (constraint-based geometry), `_ContactKeyboard`, `_StatusResume` | `contact` |

**Floating / overlay pieces**

| Piece | File | Notes |
|---|---|---|
| Top-left name "Ranjith V P" | `_BrandMark` in `core/app_shell.dart` | Shown after the hero. Blurred dark backing. Click returns to the hero. |
| Resume dialog | `screens/resume_dialog.dart` (278 lines) + `screens/widgets/resume/` | Real resume content and PDF actions remain. Four Blender WebP clips in `assets/paper/` cover open/close/share/download; Share returns to the preview. Reduced motion skips clips. PDF source: `assets/V_P_Ranjith_resume.pdf`. |
| Project detail dialog/sheet | `widgets/work/projects/project_detail_sheet.dart`, `work_workspace_section.dart` | Desktop dialog has a 72% black barrier, raised surface and top-right close button. Mobile uses the detail sheet. |
| Escape closes overlays | `main.dart` `_RootEscape`, `common/widgets/escape_dismiss.dart`, journey key handler | Journey uses one route-aware card handler; the root fallback only handles the top route. Resume runs its close clip before popping. |
| Loading / error | `common/loading/section_skeletons.dart`, `shimmer_box.dart`, `common/widgets/section_load_error.dart` | Shimmer, then "Try again" on failure; reduced-motion aware. |
| Admin screens | `main_admin.dart`, `screens/admin_panel.dart`, `services/admin_api.dart` | Run separately with `flutter run -t lib/main_admin.dart`; admin code is not in the public `main.dart` build. |

**Shared basics**

- Theme colours/fonts: `core/app_theme.dart` (dark is forced in `main.dart`; bg `#0B0A09`, accent `#FFA85B`, Outfit + JetBrains Mono).
- Breakpoints: `core/responsive.dart`; shared layout/loading widgets use its constants, with some section-specific values still in screens.
- Reduced motion: `services/about_motion_preference*.dart` → `prefersReducedMotion(context)` or live `ReducedMotionState`.
- Data loading: `services/portfolio_api.dart` (bundled JSON). Models use tolerant readers in `models/json_read.dart`; resume content is in `models/resume_content.dart`.
- Web helpers with stubs: `services/about_scroll_lock*`, `secure_link_opener*` (http/https/mailto only), and `file_download*`.
- Removed dead code: `work_in_progress_overlay.dart` and `core/floating_section_nav.dart`.

---

## 3. Assets (what's heavy)

- `frontend/pubspec.yaml` bundles direct files in `assets/` plus explicitly listed subfolders. **New subfolders must be listed**: current ones include `assets/images/technologies/`, `assets/images/projects/`, `assets/paper/`, and `assets/showcase/`.
- In use: `hero_portrait.jpg` 257 KB, `about_keyboard_orange.jpg` 138 KB, `profile_avatar.jpg` 160 KB, resume PDF 304 KB, and three showcase JPEGs.
- Project cards use four 1200×675 WebP images in `assets/images/projects/` (about 5–23 KB each): CI/CD, container cluster, mobile app, data pipeline.
- Resume clips in `assets/paper/` total about 2.0 MiB and load only with the dialog. Prototype source remains in `paper_motion/`.
- The 21 unused PNGs moved to `design/unused/` (not bundled). Three approved spare project-card WebPs are in `design/project_artwork/` for later use.
- `assets/showcase/*.jpg` still duplicate files in `web/showcase/aws-eks-cicd/images/` because both the Flutter dialog and static showcase use them.
- Current local release size: **36.08 MB total**, **5.55 MB assets**, **2.63 MB main.dart.js** (the original review measured about 58 MB total).
- In `web/`: small favicon, `apple-touch-icon.png`, `og-cover.jpg`, `robots.txt`, `sitemap.xml`.

---

## 4. How to check changes quickly (don't redo everything)

| Changed | Minimum check |
|---|---|
| Any Dart file | `cd frontend; C:\flutter\bin\flutter.bat analyze` then `C:\flutter\bin\flutter.bat test` (12 tests: config smoke, tolerant models, link schemes) |
| Layout / visuals | `C:\flutter\bin\flutter.bat build web --release` (about 75–100 s), serve `$env:PORT='8378'; node .tmp\qa\static-server.js`, screenshot only the changed section at 1440x900 and 390x844 (add 820x1180 for timeline work) |
| New asset subfolder | List it in `frontend/pubspec.yaml`, rebuild, then confirm the file exists under `build/web/assets/assets/<subfolder>/`; an HTTP 200 alone can be the QA server's HTML fallback |
| Showcase HTML | No Flutter build needed. Open `http://localhost:8378/showcase/aws-eks-cicd/` or the file directly |
| portfolio.json | Analyzer is not enough. Load the page and check the section that reads that key (table in section 2) |
| Backend | `cd backend; .\.venv312\Scripts\python -m pytest tests -q` (24 tests) |

**Browser testing notes**
- Flutter draws on a canvas. Click `flt-semantics-placeholder`, then inspect `flt-semantics` controls.
- Use real mouse moves, clicks and key presses. Synthetic events don't trigger Flutter hover.
- Never use `set media` emulation; it causes a config loop. Reduced-motion checks remain manual.
- If the agent-browser daemon gets stuck, kill only processes whose command line matches `agent-browser`.
- **A pixel diff is not proof.** Check the expected text/element and exercise the action (lesson from UI-01).

---

## 5. Issues (short index; full detail in `test_discussion.md`)

Verification artifacts live in `.tmp/qa/reviews/<review-name>/` (gitignored). This round: `.tmp/qa/reviews/pending-work-review/`.

### Open

1. Remaining smaller polish: UI-10 to UI-18 (including truncated mobile card titles), UX-11, UX-17, UX-18 and UX-19.
2. Manual checks still needed: physical touch devices/Android Back, NVDA or VoiceOver, OS reduced motion, slow networks, loading/error states.
3. The existing Cupertino font build warning remains; no missing visible icon was found. Wasm dry run succeeds.

### Won't do / kept (owner decision)

- UX-02: section navigation bar / Resume reachable everywhere. Nav code is removed; Resume remains in hero and Contact.
- UX-09: a separate close button for About "Read more".
- UI-05 node movement: keep journey nodes sliding sideways when a card opens.

### Resolved

- 2026-12-01: frontend smoke tests; CI analyze/test and pinned Flutter; `404.html`; hero/keyboard JPEGs; avatar rename; favicon/OG/robots/sitemap; LICENSE; `.gitattributes`; backend test discovery.
- 2026-12-02, UI-01/UX-01, UI-02/UX-03, UI-03: Core stack chip, brand backing/Home action, full showcase screenshots.
- 2026-12-02, UX-04/UX-10 and UX-05–08/CODE-09: honest row labels, public Resume Share URL, accessible names/keyboard flow/targets, showcase focus trap.
- 2026-12-02, UI-06 and UI-04/UI-05/UX-12: readable hero buttons and journey cards, edge fades, scrollbar below labels, full long current-role label.
- 2026-12-02, UI-07/08/09: compact mobile About, visible GitHub selected state, darker/raised project dialog with top close.
- 2026-12-02, UX-13/UX-14: meaningful journey labels; unpublished blog entries and the empty blog panel hidden.
- 2026-12-02, CODE-02/03/UX-16: 21 unused PNGs moved out; four lightweight card WebPs added; release down from about 58 MB to 36.08 MB.
- 2026-12-02, CODE-05–08/10–16/19 and UX-15: tolerant models + tests, route-aware journey Escape, conditional pulse, painter equality, absolute OG image, dead-code/admin separation, shared breakpoints, file splits, `package:web`, safe link schemes, compatible package updates, consistent reduced-motion helpers.
- 2026-12-02, CODE-17: production docs disabled, metrics admin-protected, SVG upload/CSP hardening, placeholder email in backend README. Backend: 24 tests pass.
- 2026-12-02: all four paper clips integrated with the real resume. Open/share/download/close and outside/Escape dismissal were browser-checked; Share stays open, Download produced the PDF, reduced motion bypasses clips in code.
- 2026-12-07: removed the accidentally committed nested `portfolio/` generated files and ignored that directory. No other tracked build/cache/log/database artifacts were found.

---

Last updated: 2026-12-07 (nested generated-file cleanup).
