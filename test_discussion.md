# Test Discussion: UI, UX and Code Testers

This document brings together three separate test reviews of the portfolio site, one from each tester. Each tester looked at the site from a different angle, and each wrote a detailed report:

| Tester | Focus | Detailed report | Score |
|---|---|---|---|
| UI tester | How the site **looks**: layout, spacing, colour, text, screen sizes | `docs/testing/ui_test_report.md` | 6.5 / 10 |
| UX tester | How the site **feels to use**: finding things, clicking, keyboard, screen readers | `docs/testing/ux_test_report.md` | 6 / 10 |
| Code tester | How the site is **built**: errors, tests, file sizes, security | `docs/testing/code_test_report.md` | 7 / 10 |

The testers worked from the commit `1aee4f9` on the `ranjith` branch. They used the release build at `http://localhost:8378` and the AWS EKS showcase page. No source code was changed during testing.

---

## 1. Fix list and status

The site has a strong, consistent dark style. The code is clean: the analyzer finds no issues and the build works. But a visitor will hit a few clearly broken things within the first minute. These need fixing before the site is shared with recruiters.

**Launch fixes and current status:**

- [x] **Core stack tooltip (UI-01, UX-01), fixed 2026-12-02.** Released the overlay constraints and capped the chip at 160px. Read desktop hover (Python) and keyboard (Scala) screenshots: names appear above their icons, About and skills remain visible, and the grid does not move. Checked the existing mobile honeycomb at 390x844. Original finding: a blank full-screen tooltip hid the section.
- [x] **Fixed name backing and Home action (UI-02, UX-03), fixed 2026-12-02.** Added the owner's selected blurred dark backing. Read scrolled screenshots at 1440x900 and 390x844: content beneath the name is obscured. Clicking the name returned to the hero and showed Explore Portfolio at both sizes. Original finding: content showed through the name and clicking opened email.
- [x] **Showcase image crop (UI-03), fixed 2026-12-02.** Added `height: auto`, removed the forced aspect ratio, and used `object-fit: contain`. All 16 original images loaded and matched their natural aspect ratio at 1440x900 and 390x844. Read screenshots show the full first tiles and captions rather than vertical slices. Original finding: wide screenshots were cropped into narrow strips.
- [x] **Project row label (UX-04).** Rows say "details" and open their existing project detail dialog.
- [x] **Resume Share (UX-10).** Share copies the absolute public GitHub Pages PDF URL and displays "Resume link copied".
- [x] **Accessible names and project dialog role (UX-05).** Resume and social names appear once per control. Project details use a dialog rather than an alert, and the timeline background tap area no longer appears as an unnamed action.
- [x] **Keyboard traversal (UX-06).** Core stack and journey timeline each use a single Tab stop with arrow-key navigation. A Tab-only pass from the top reached Contact's Email button in 24 presses at 1440×900 and 16 at 390×844. Screenshots show the focused Contact button at both sizes and an orange focus outline when an arrow key selects a Core stack icon.
- [x] **Showcase lightbox focus (UX-07, CODE-09).** Tab and Shift+Tab cycle through viewer controls, and the accessibility tree excludes the inert page behind the viewer. After advancing an image, Escape returns focus to the opening thumbnail.
- [x] **Target sizes in scope (UX-08).** Resume, project rows, and close controls use a minimum 44px target. The report's other small actions remain outside this pass.
- [ ] ~~**Section navigation and Resume access (UX-02).**~~ **Won't do (owner decision).** The top bar stays off; Resume is reachable from the hero and Contact.
- [ ] ~~**About "Read more" close button (UX-09).**~~ **Won't do (owner decision).**
- [x] **Hero button contrast (UI-06), fixed 2026-12-02.** Outlined buttons use full-strength text on a 64% black fill with a stronger border. Screenshots at 1440x900, 820x1180 and 390x844 show both labels clearly over the photo.
- [x] **Journey card, labels and scroll hint (UI-04, UI-05, UX-12), fixed 2026-12-02.** The card is 86% opaque with blur; long entries show a scrollbar and a bottom fade. The scrollbar sits below the labels, and strip edges fade when more timeline exists. The current role label sits below its node so "Software Development Engineer" and "PRESENT" are fully visible. The owner chose to keep nodes sliding when a card opens.
- [x] **Mobile About, GitHub and project dialog (UI-07, UI-08, UI-09), fixed 2026-12-02.** Mobile About uses compact natural-height spacing. GitHub remains light when selected. The desktop project dialog has a 72% black backdrop, raised surface and a 44px top-right close control.
- [x] **Journey content and empty blog (UX-13, UX-14), fixed 2026-12-02.** "CGPA 7" and "SDE" are now the degree and full role title. Planned blog entries are filtered out, and the blog panel is hidden until a published entry has a URL.
- [x] **Asset weight (CODE-02, CODE-03, UX-16), fixed 2026-12-02.** The 21 unused PNGs moved to `design/unused/`. Four project cards use display-size WebP artwork (about 5–23 KB each). The local release is 36.08 MB total with 5.55 MB assets, down from about 58 MB in the original review.
- [x] **Code hygiene and reduced motion (CODE-05 to CODE-08, CODE-10 to CODE-16, CODE-19, UX-15), fixed 2026-12-02.** Models tolerate wrong JSON types; journey Escape/pulse/repaint behavior was tightened; admin code has a separate entry point; large landing/social/resume files were split; link schemes are restricted; browser helpers use `package:web`; reduced-motion helpers cover the browser preference. Twelve frontend tests pass.
- [x] **Backend exposure and SVG handling (CODE-17), fixed 2026-12-02.** Production docs are disabled, metrics require admin auth, SVG uploads are rejected, served SVGs receive a restrictive CSP, and the backend README uses a placeholder email. Twenty-four backend tests pass.
- [x] **Blender resume clips, fixed 2026-12-02.** The four `paper_motion` clips are bundled in `assets/paper/` and play behind the real resume content. Share copies the public link and brings the preview back; Download saves the PDF; Close and Escape use the close clip; reduced motion skips the clips.

Verification artifacts are saved locally in `.tmp/qa/reviews/accessibility-review/`. Chrome accessibility tree dumps and browser-dispatched keyboard input were used. A dedicated screen reader and a physical touch device were outside this verification.

Historical browser verification of the reverted top bar at 1440×900, 390×844, and 320×844: Work reached "The Journey So Far", Contact reached "Let's Build Something", About reached "A Little About Me", and Resume opened the preview. The brand and navigation did not overlap.

Verification for the retained fixes: Share copied the same public URL at all three sizes, and opening the copied URL in a new tab returned HTTP 200 with `application/pdf`. Desktop project rows labelled "details" opened their project dialogs. The analyzer reported zero issues, all three tests passed, and the release build succeeded. A second build verified the pointer activation fix found during the first browser pass.

Launch-fix verification (2026-12-02): `flutter analyze` found 0 issues; all 3 Flutter tests passed; one release web build succeeded with existing Wasm and Cupertino font warnings. Local screenshots are in `.tmp/qa/reviews/launch-fixes-review/` (desktop tooltip hover/keyboard, desktop/mobile About, scrolled name, return to hero, and showcase). The text Python and Scala was visually confirmed in small chips; the About text and skills stayed visible. Both-size real mouse clicks on the name returned to visible hero actions. At 390px the site uses the existing honeycomb, so the desktop tooltip grid is not applicable. Real-device touch, real screen readers, and every individual icon hover were not verified. Findings below remain the original historical review; unrelated sections were not re-tested.

Pending-work verification (2026-12-02): `flutter analyze` found 0 issues, all 12 frontend tests and 24 backend tests passed, and the release build succeeded. Screenshots and the build log are in `.tmp/qa/reviews/pending-work-review/`. Browser checks at 1440×900, 820×1180 and 390×844 covered all four project-card images, the full journey labels, hidden blog, compact mobile About, light selected GitHub icon, and project-dialog presentation. Resume open/share/download/close clips were seen; Share returned to the preview, Escape and outside tap closed it, and Download produced `V_P_Ranjith_resume (1).pdf` (311,697 bytes). Reduced motion was code-reviewed only; physical devices and a real screen reader were not used.

---

## 2. What each tester found, in plain words

> This is the original review at commit `1aee4f9`. It is kept as written; see section 1 for what has been fixed since.

### UI tester: "Does it look right?"

The UI tester checked desktop (1440 wide), tablet (820 wide) and mobile (390 wide) layouts.

- **Good:** The colours, fonts and dark theme are consistent. All text colours pass contrast checks comfortably. Body text is 8:1 or better, and the orange accent is 10.4:1.
- **Broken:**
  - The Core stack tooltip (above).
  - The name overlapping content (above).
  - The cropped showcase images (above).
- **Rough edges:**
  - On tablet, the Journey scrollbar covers some labels. On mobile, the last Journey label is cut off mid-word.
  - The Journey detail card is so see-through that the heading behind it shows through its text.
  - The hero buttons look faint on top of the photo.
  - Mobile About has large empty gaps.
  - The Core stack icons mix filled and outline styles. The GitHub icon nearly disappears when highlighted.
  - The project dialog barely darkens the page behind it, and it only has a close button at the bottom.
  - Several smaller issues: faint borders, a wrapping label, cut-off mobile card titles, and a missing Work heading.

### UX tester: "Is it easy to use?"

The UX tester used the site as two visitors would: a recruiter with 60 seconds, and a technical hiring manager digging into the details.

- **Good:** The first impression is clear and the projects are easy to find. The Journey timeline opens and closes properly with mouse, tap and the Escape key.
- **Confusing:**
  - After the top of the page there is no menu and no Resume button, so the visitor has to scroll everywhere.
  - Project rows say "source ↗", but they open a details window instead of the source code.
  - Resume "Share" copies text that is not a working link.
  - The About "Read more" window has no clear close button.
  - All five blog entries say "Planned", so that section looks empty.
  - Journey labels like "CGPA 7" and "SDE" are too short to be meaningful.
- **Accessibility (people using keyboards or screen readers):**
  - Screen readers hear repeated or noisy names, such as "View Resume View Resume Resume".
  - Project windows are announced as "Alert".
  - Pressing Tab walks through all 37 Core stack icons before reaching the projects.
  - Many buttons are smaller than the recommended 44 px touch size, for example the 32 px close buttons.
  - In the showcase image viewer, Tab escapes to the page behind it.
- **Speed:** The first load is heavy. The app code is about 3 MB and the rendering engine about 7 MB, and three PNG images are around 2 MB each.

### Code tester: "Is it built well?"

- **Good:**
  - The analyzer finds 0 issues.
  - The release build works (67.5 seconds).
  - No secrets are committed.
  - Every image the code uses exists.
  - The new Journey and Core stack code cleans up its timers properly.
  - The backend's 19 tests pass.
- **Biggest gap:** There are **no frontend tests at all.** Any future change could break something without anyone noticing.
- **Waste:** 21 image files (about 20 MB) are bundled into the site but never used. These include the 17 PNGs still staged in `frontend/assets/`. Two in-use PNGs are about 2 MB each and could be much smaller.
- **Safety net:** The deploy workflow publishes the site without running the analyzer or tests. The Flutter version is also not pinned.
- **Smaller items:**
  - Wrong-type values in `portfolio.json` could crash a section.
  - Some old browser libraries are still in use.
  - There are a few very large files.
  - There is some unused code (`WorkInProgressOverlay`, the admin screens).
  - The backend `/metrics` and `/docs` pages are public.

---

## 3. Where the testers agree and disagree

**They agree on:**

- **The Core stack tooltip is the top bug.** The UI and UX testers each hit the same blank box.
- **The fixed name in the top-left needs a background and a better click action.** Both the UI and UX testers raised this.
- **Images are too heavy.** The UX tester felt it in load time, and the code tester measured the file sizes and the unused assets.
- **The showcase image viewer lets keyboard focus escape** (UX-07, CODE-09).
- **The Journey detail card is hard to read** because it is so see-through (UI-05, UX-12).

**They disagree on one point:**

- The code tester judged the Core stack tooltip code "sound", while both browser testers saw it break. The code is tidy (timers and overlays are cleaned up), but it never limits the tooltip's size. That is a layout mistake you only see when the page is running. **The browser testers are right here.**
- This also corrects an earlier claim from the build session. The Core stack hover was reported as "pixel-verified" because about 2,220 pixels changed on hover. A blank box also changes pixels, so that check did not prove the name appeared. Only the live tests showed the real bug.

---

## 4. Suggested fix order

| Priority | Fix | Found by | Rough effort | Status |
|---|---|---|---|---|
| 1 | Give the Core stack tooltip a size limit so it shows a small name chip | UI-01, UX-01 | Small | Done |
| 2 | Add a background to the fixed name, and make it scroll to the top | UI-02, UX-02, UX-03 | Small | Done |
| 3 | Add `height: auto` to showcase images so the full screenshot shows | UI-03 | Very small | Done |
| 4 | Turn the section menu back on, or add a visible Resume button that stays reachable | UX-02 | Medium | Won't do (owner decision) |
| 5 | Rename "source ↗" or make it open the source; fix Resume Share to copy a real link | UX-04, UX-10 | Small | Done |
| 6 | Make the Journey card less see-through; fix cut-off labels and the scroll hint on mobile | UI-04, UI-05, UX-12 | Small | Done 2026-12-02 (node sliding kept by owner) |
| 7 | Compress the large PNGs; drop or move the 21 unused assets out of the bundle | CODE-02, CODE-03, UX-16 | Small | Done 2026-12-02 |
| 8 | Clean up screen reader names, Tab order, and showcase viewer focus; enlarge small buttons | UX-05 to UX-08, CODE-09 | Medium | Done |
| 9 | Add basic frontend tests, and run the analyzer and tests in the deploy workflow | CODE-01, CODE-04 | Medium | Done |
| 10 | Smaller polish items listed in each report | various | Small each | Partial: UI-07/08/09 done; remaining items open |

The UI tester estimates that fixes 1–3 alone would lift the visual score from about 6.5 to about 8 out of 10.

---

## 5. What was not tested

None of the testers could check these, so they still need a real-device check:

- Real phones and tablets with touch, and the Android Back button.
- The "reduce motion" accessibility setting. The browser tool's emulation of it is unreliable, so it was skipped. The new resume clips and journey animations were code-reviewed for reduced motion but not checked with the OS setting.
- A real screen reader such as NVDA or VoiceOver. Names were read from the accessibility tree instead.
- Slow mobile networks.
- Loading and error screens. Resume download was checked in the 2026-12-02 browser round.
- A light theme. The site is locked to dark mode.

A few findings are marked "needs confirmation" in the reports. One example is a single case where tapping outside a Journey card on mobile also opened the project underneath (UX-18). It did not happen again on two retries.
