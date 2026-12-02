# Project Map (read this first)

A rough map of the portfolio, so you don't need to reread every file and screen each time.
**Update it after every change**: when you add, remove, rename or move a file, a section or a behaviour, edit the matching line here in the same change. Bump "Last updated" at the bottom.

---

## 1. What this repo is

| Part | Path | What it does | Runs where |
|---|---|---|---|
| Public site | `frontend/` | Flutter web, one long scrolling page. Content comes from `frontend/config/portfolio.json` (bundled, no backend calls). | GitHub Pages `https://ranji-07.github.io/blog_me_07/` (base href `/blog_me_07/`) |
| Showcase page | `frontend/web/showcase/aws-eks-cicd/index.html` | Plain HTML/CSS/JS case study. 16 screenshots in auto-scroll strips + lightbox. Figure images use `width: 100%; height: auto; object-fit: contain` to preserve the full source aspect ratio. | Same Pages site, `/showcase/aws-eks-cicd/` |
| Backend | `backend/` | FastAPI CMS, admin, email outbox, analytics. **Not used by the public site.** | Local only (`start-local.bat`, port 8000) |
| Deploy | `.github/workflows/deploy-static.yml` | On push to `main` (frontend changes): `flutter pub get`, `analyze`, `test`, build, copy `index.html` to `404.html`, deploy. Flutter pinned to 3.35.4, pub cache on. | GitHub Actions |
| Notes | `plan.md` (gitignored), `docs/PROJECT_STATUS.md`, `docs/testing/*`, `test_discussion.md` | Task list, status, test reports | n/a |

Work branch: `ranjith`. Deploys only happen from `main`.

---

## 2. UI screen map (top to bottom of the page)

The whole site is `AppShell` (`frontend/lib/core/app_shell.dart`): one `SingleChildScrollView` with 4 sections plus floating pieces on top.

| # | Section on screen | Main file | Pieces inside (files) | Content key in portfolio.json |
|---|---|---|---|---|
| 1 | **Landing / hero**: photo, name, typing role, Explore / View Projects, Resume | `screens/landing_page.dart` (1141 lines, the biggest) | `_HeroBackground`, `_TypewriterCursor`, `_IdentityBlock`, `_LandingResumeButton`, `_LandingButton`, `_LandingSkeleton`; social icons `common/social/social_links.dart` | `about` (name, roles, portrait_url, hero_background_asset = `assets/hero_portrait.jpg`, resume) |
| 2 | **About**: intro + Read more, Core stack, skills | `screens/about_page.dart` | Read more panel `widgets/about/about_floating_panel.dart` + `about_panel_controller.dart`; Core stack desktop icon grid `widgets/about/core_stack_icons.dart` (hover/focus name chips, max 160px, overlay constraints released); honeycomb `core_stack_honeycomb.dart`; skills `skills_terminal.dart`, `skills_card_stack.dart` (mobile), `skills_summary_line.dart`; icons `technology_icon.dart` (SVGs in `assets/images/technologies/`) | `about.about_me`, `about.skill_categories` |
| 3 | **Journey + Work**: timeline, then Projects / Blog terminals | `screens/journey_page.dart` | Timeline: `widgets/work/work_timeline_section.dart` → `widgets/journey_timeline.dart` + `widgets/journey/` (`journey_layout.dart` math, `timeline_painter.dart` dotted line, `timeline_node.dart` icons/labels/hover, `floating_detail_card.dart` glass card). Work: `widgets/work/work_workspace_section.dart` (terminals, `_ProjectRow` "details" opens project details), `widgets/work/projects/` (`projects_deck.dart`, `project_detail_sheet.dart`, `project_artwork.dart`, `project_deck_style.dart`) | `journey.events`, `projects.projects`, `blog.entries` |
| 4 | **Contact**: copy, Open to Work, social, resume | `screens/contact_page.dart` | `common/layout/contact_layout.dart` (shared geometry), `_ContactKeyboard`, `_StatusResume` | `contact` |

**Floating / overlay pieces**

| Piece | File | Notes |
|---|---|---|
| Top-left name "Ranjith V P" | `_BrandMark` in `core/app_shell.dart` | Shown after the hero. Clipped dark backing (94% opacity) with 12px backdrop blur. Click returns to the hero through `_scrollTo`; tooltip says "Back to Home". |
| Section nav bars (desktop/mobile) | `core/floating_section_nav.dart` | Top navigation is disabled. UX-02 is open while an alternative is planned. |
| Resume dialog | `screens/resume_dialog.dart` (729 lines) | Paper animation, Share/Download. Share copies the absolute GitHub Pages URL for the bundled PDF. PDF source is `assets/V_P_Ranjith_resume.pdf`. |
| Project detail dialog | `widgets/work/projects/project_detail_sheet.dart` | Page behind gets blur via `_projectSheetOpen` in app_shell. |
| Escape closes overlays | `main.dart` `_RootEscape`, `common/widgets/escape_dismiss.dart`, journey_timeline key handler | Three handlers (CODE-06). |
| Loading / error | `common/loading/section_skeletons.dart`, `shimmer_box.dart`, `common/widgets/section_load_error.dart` | Each section shows shimmer, then "Try again" on failure. |
| Admin screens | `screens/admin_panel.dart`, `services/admin_api.dart` | Routes `/admin/*`; can't work on Pages (no backend). |

**Shared basics**

- Theme colours/fonts: `core/app_theme.dart` (dark is forced in `main.dart`; bg `#0B0A09`, accent `#FFA85B`, Outfit + JetBrains Mono).
- Breakpoints: `core/responsive.dart` (but 600/1024 are also hard-coded in some files).
- Reduced motion: `services/about_motion_preference*.dart` → `prefersReducedMotion(context)`.
- Data loading: `services/portfolio_api.dart` (reads bundled JSON). Models: `models/about_profile.dart`, `journey_content.dart`, `project.dart`, `technology.dart`.
- Web-only helpers with stubs: `services/about_scroll_lock*`, `secure_link_opener*`.
- Known dead code: `widgets/work/work_in_progress_overlay.dart`.

---

## 3. Assets (what's heavy)

- `frontend/pubspec.yaml` bundles the **whole** `assets/` folder, so every file there ships.
- In use: `hero_portrait.jpg` 257 KB (hero), `about_keyboard_orange.jpg` 138 KB (Contact backdrop), `profile_avatar.jpg` 160 KB (avatar; was "WhatsApp Image…"), contact tree PNGs about 0.85 MB each.
- **Not used anywhere**: the 17 staged PNGs (`ai_conversation.png` … `work_glass_panels.png`, about 19 MB total), `1698535.png`, `resume.png`.
- `assets/showcase/*.jpg` (3) duplicate files in `web/showcase/aws-eks-cicd/images/`.
- In `web/`: `favicon.png` is now a 1.8 KB 48px icon (was 395 KB); `apple-touch-icon.png` 12 KB; `og-cover.jpg` 70 KB (social preview card); `robots.txt`, `sitemap.xml`. The old `favicon-r07-*.png` files were removed.

---

## 4. How to check changes quickly (don't redo everything)

| Changed | Minimum check |
|---|---|
| Any Dart file | `cd frontend; C:\flutter\bin\flutter.bat analyze` then `C:\flutter\bin\flutter.bat test` (3 smoke tests parse the bundled config) |
| Layout / visuals | Build once: `C:\flutter\bin\flutter.bat build web --release` (about 70–90 s), serve: `$env:PORT='8378'; node .tmp\qa\static-server.js`, screenshot **only the section you changed** at 1440x900 and 390x844 |
| Showcase HTML | No Flutter build needed. Open `http://localhost:8378/showcase/aws-eks-cicd/` (after a build copies it) or the file directly |
| portfolio.json | Analyzer is not enough. Load the page and check the section that reads that key (table in section 2) |
| Backend | `cd backend; .\.venv312\Scripts\python -m pytest tests -q` or `python -m unittest discover -s tests -q` (19 tests; `tests/__init__.py` added, pytest in requirements.txt) |

**Browser testing notes**
- Flutter draws on a canvas. To read buttons, run `document.querySelector('flt-semantics-placeholder').click()`, then read the text of `flt-semantics[role=button]`.
- Use real mouse moves, clicks and key presses. Synthetic events don't trigger Flutter hover.
- Never use `set media` emulation; it causes a config loop.
- If the agent-browser daemon gets stuck, kill only processes whose command line matches `agent-browser`.
- **A pixel diff is not proof.** Always check that the expected text or element actually appears (lesson from UI-01).

---

## 5. Open issues (short index; full detail in `test_discussion.md`)

1. Plan a way to jump between sections and reach Resume throughout the page (UX-02).

Resolved on 2026-12-01: frontend smoke tests added (`frontend/test/portfolio_config_test.dart`), the workflow now runs analyze + test on pinned Flutter 3.35.4 and ships `404.html`, heavy hero/keyboard PNGs converted to JPEG, the avatar was renamed to `profile_avatar.jpg`, the favicon is small, plus `og-cover.jpg`, `robots.txt`, `sitemap.xml`, `LICENSE` (all rights reserved), `.gitattributes`, and `backend/tests/__init__.py`.

---

Resolved on 2026-12-02: Core stack tooltip (UI-01 / UX-01) now sizes to its text with a 160px cap. Desktop hover and keyboard screenshots show Python and Scala chips with About and skills content visible. Mobile retains its existing honeycomb.

Resolved on 2026-12-02: Brand backing and Home action (UI-02 / UX-03). Read screenshots at 1440x900 and 390x844 with content behind the name; background text is obscured. Real mouse clicks returned to the hero with Explore Portfolio visible.

Resolved on 2026-12-02: Showcase screenshot crop (UI-03). Removed the forced crop, added `height: auto`, and used `object-fit: contain`. All 16 originals loaded and matched their natural aspect ratio at 1440x900 and 390x844; read screenshots show full-width tiles and captions. Verification artifacts are local in `frontend/.dart_tool/launch-fixes-review/`. `flutter analyze`: 0 issues; `flutter test`: 3 passed; one release build succeeded (existing Wasm/Cupertino font warnings). Desktop tooltip hover/focus and both-size brand clicks were checked in headless Chrome; real-device touch and exhaustive per-icon hover were not checked.

Resolved on 2026-12-02: Project rows labelled "details" (UX-04) and Resume Share copies the public PDF URL (UX-10).

Resolved on 2026-12-02: Core stack and journey timeline each use one Tab stop with arrow-key navigation. Hero, social, and Resume controls expose a single accessible name per control. Project details use a regular dialog on desktop and a sheet on mobile. Resume, project rows, and the close controls in scope have 44px minimum targets. The showcase lightbox traps focus, makes the background inert, and restores the opening thumbnail on close.

Last updated: 2026-12-02 (keyboard navigation and accessibility).
