# UX Test Report: Ranjith V P Portfolio

Tester role: UX tester (user experience, flows, interaction, accessibility)
Build under test: release build in `frontend/build/web`, served at http://localhost:8378/
Date of test: 1 December 2026
Evidence (screenshots): `E:\PORTFOLIO_R\.tmp\qa\testers\ux\`

## 1. Summary

**Verdict: Good foundation, but not ready to impress a recruiter without fixes.**
**Score: 6 / 10**

The site makes a strong first impression. It is dark and cinematic, the hero says who Ranjith is and what he does, and the journey timeline and project detail dialogs feel polished. Keyboard users can close every modal I opened with Escape, and the static showcase page is the most accessible part of the site.

Four problems hold the score back:

1. On desktop, hovering or tabbing to any Core stack icon draws a large blank black panel over the About section, and the technology name never appears (UX-01). This is the most visible defect a visitor will hit.
2. Once the visitor scrolls past the hero, there is no navigation and no resume button. The only fixed element is the name "Ranjith V P". Clicking it opens an email dialog instead of going back to the top, and it overlaps page content as you scroll (UX-02, UX-03).
3. Project rows say "source ↗" but open an in-page dialog. Several close buttons and links are smaller than 44 px (UX-04, UX-08).
4. Screen reader names are noisy and duplicated ("View Resume View Resume Resume"), and the keyboard order through the Core stack runs column by column across 37 stops (UX-05, UX-06).

## 2. Who I tested as and how

**Personas**

- **Recruiter with 60 seconds.** Wants to know who this is, what role he fits, whether the work looks credible, and how to get the resume and contact details.
- **Technical hiring manager.** Opens project details, checks the journey timeline, inspects the tech stack, reads the showcase evidence and follows links to repositories.

**Setup**

- Headless Chrome 158 driven by agent-browser through a dedicated CDP port. I used real mouse moves, clicks, wheel scrolling and key presses, not synthetic DOM events.
- Desktop viewport 1440x900 and mobile viewport 390x844.
- I turned on Flutter semantics (by clicking `flt-semantics-placeholder`) and read accessible names and sizes from the `flt-semantics` tree.
- I backed up observations with code review of the relevant Dart and HTML files.

**What I could not test**

- **Real touch input.** On mobile I used mouse-pointer clicks inside the mobile layout, so I could not test true touch gestures, long-press, or swipe in the lightbox.
- **Device Back button.** I only reviewed the code: `PopScope` exists in the journey timeline.
- **OS-level reduced motion.** I did not use media emulation because it is known to wedge the browser daemon, so reduced-motion handling is code review only.
- **A real screen reader.** I did not run NVDA or VoiceOver. Screen reader findings come from the semantics tree.
- **Network throttling.** Load-time comments are based on asset sizes and an unthrottled local load.
- **Error and skeleton states.** I did not trigger them live, because that would need a broken backend. These are code review only.
- **Downloading and sharing the resume.** I did not exercise these in the browser. They are code review only.

## 3. Journey walkthroughs

### 3.1 Recruiter, desktop 1440x900

1. **Landing.** The hero loads in about 1 second locally. For a moment it shows only "Hello, I'm a" with an empty typing cursor, then the role types in ("Cloud Engineer", "Platform Engineer", "Forward Deployed Engineer"). The portrait, name (top left), Resume button (top right), social icons and two calls to action ("Explore Portfolio", "View Projects") are clear. **Felt good**, apart from the blank typing moment (UX-17).
2. **"View Projects".** Smoothly scrolls to "The Journey So Far" with the project and blog terminals beneath. **Felt good.**
3. **Scrolling down.** The top-right Resume button scrolls away and nothing replaces it. A floating "Ranjith V P" label stays at the top left with no background, so text slides under it (for example, it sits on top of the `boodskap/` folder label). **Confusing.** There is no way to jump between sections or reach the resume again without scrolling back to the top or to the footer (UX-02, UX-03).
4. **Clicking the floating name** (to go "home") opens an email dialog. Its tooltip says "Email the portfolio owner". **Surprising** (UX-02).
5. **Contact (footer).** Four unlabeled icons: mail, GitHub, LinkedIn and a document icon for the resume. Hovering shows a tooltip with the full address or URL, which is good. Clicking mail opens a "quick email" dialog that shows a masked address (`ran********5@gmail.com`) with a copy button. **Mixed.** It works, but a recruiter cannot read the address they are about to email (UX-11).
6. **Resume.** The top-right Resume button opens a white paper-style preview with Share and Download pills floating over the text. Escape closes it after a 1.1 second "paper" exit animation. **Felt good**, but Share falls back to copying an unusable text string (UX-10).

### 3.2 Technical hiring manager, desktop

1. **About.** "A Little About Me", a "Read more ↗" link, a Core stack grid of 37 grey icons, and a skills terminal. "Read more" opens a blurred dialog with the full bio. It has no visible close button: the "Read less" button is clipped to 6 px tall. Escape and clicking outside do close it (UX-09).
2. **Core stack.** Hovering Terraform, or tabbing onto Python, turns the icon to full colour, but a large opaque black rectangle appears above it. It covers the About heading, the bio text and part of the skills terminal, and the technology name is not visible anywhere. **Broken** (UX-01). Screenshots: `c02_hover.png`, `k10.png`.
3. **Journey timeline.** Hovering a node opens a frosted-glass detail card above it, and the neighbouring nodes move aside. Moving the pointer away closes it after a short delay, as designed, and the card stays up during the 240 ms grace window. **Felt good.** The card's content is cut off at the bottom with no hint that it scrolls, and the very transparent glass lets the terminal behind it show through (UX-12). Node titles such as "CGPA 7" and "SDE" read oddly (UX-13).
4. **Projects terminal.** Rows look like a file tree. The first row says "details →" and the other three say "source ↗". All four open the same in-page detail dialog, and none goes straight to source (UX-04). The dialog is rich (summary, "What it does", sub-projects with repository buttons, a "Live page" link, and a stack chip list) and closes with Escape, an outside click or the Close button. **Felt good once open.**
5. **Blog terminal.** Five entries, all marked "Planned". Clicking one opens a dialog saying it will be published later. **Feels empty** (UX-14).
6. **Showcase page** (`/showcase/aws-eks-cicd/`). Clean, semantic HTML with a breadcrumb, a back link, three repository links and three chapters of auto-scrolling screenshot strips. Strips pause on hover and focus. Enter on a thumbnail opens the lightbox with focus on "Close ✕", and arrow keys step through 16 images. **Felt good.** However, Tab walks out of the lightbox into the page behind it, and after stepping through images, closing does not return focus to the thumbnail you started from (UX-07).

### 3.3 Visitor on mobile, 390x844

1. **Hero.** The name, "Hello, I'm a Platform Engineer", the portrait, the Resume pill and the social icons are all clear. **Felt good.**
2. **Scrolling.** The floating "Ranjith V P" label overlaps the hero's mail icon, and later the project card artwork (UX-03).
3. **Core stack.** Mobile uses a draggable honeycomb with a fixed name label under the selected icon. This works and is more discoverable than the desktop grid. The "Open all skills" arrow is only 20x28 px (UX-08).
4. **Journey.** A horizontal timeline. Tapping "Project Intern" scrolls it into place and pins a glass card with a close button. Tapping outside closes it. In one of three attempts, the outside tap also opened the project sheet underneath it. I could not reproduce this in two retries (UX-18, needs confirmation).
5. **Project deck.** Swipeable cards. Tapping the centre card opens a bottom sheet with "Close ✕". The close pill is 72x32 px (UX-08).

## 4. Findings

| ID | Severity | Where | What happened | Impact on visitor | Suggested fix |
|---|---|---|---|---|---|
| UX-01 | **High** | About > Core stack (desktop). `frontend/lib/screens/widgets/about/core_stack_icons.dart:120-145` | Hovering or focusing any icon shows a huge opaque black box above the icon, covering the About heading, bio and part of the skills terminal. The name tooltip is never visible. Cause (code-confirmed): the `OverlayPortal` child is a `CompositedTransformFollower` around a `Container`, with nothing loosening the overlay's tight full-screen constraints. The box therefore becomes the size of the screen, and its bottom-centre is pinned above the icon. The box's right edge always sits about 720 px right of the icon, which matches half the viewport width. | The first thing a curious visitor hovers looks broken. The About text is hidden, and the "hover to reveal name" feature does not work, so the stack is just 37 unlabelled grey glyphs. | Loosen the constraints in `_tooltip`, for example `Align(alignment: Alignment.topLeft, child: CompositedTransformFollower(..., child: IntrinsicWidth(child: Container(...))))`, or wrap the `Container` in `UnconstrainedBox`. Re-check at 1440 and 390 widths. |
| UX-02 | **High** | Whole page after the hero. `frontend/lib/core/floating_section_nav.dart:10` (`kSectionNavEnabled = false`) and `frontend/lib/core/app_shell.dart:245-273` | Past the hero, there is no section navigation and no Resume button. The only fixed control is the name "Ranjith V P", which opens an email dialog ("Email the portfolio owner") rather than scrolling to the top. | Recruiters cannot jump to Projects or Contact, or get back to the resume, without long scrolls. Clicking the name to go home does something unexpected. | Re-enable the floating nav, or add a slim sticky bar with About, Work, Contact and Resume. Make the brand mark scroll to the top, and keep email on the dedicated mail icon. |
| UX-03 | Medium | Floating brand mark (`app_shell.dart:252`), desktop and mobile | The fixed "Ranjith V P" label has no background or scrim, so content scrolls underneath it. Observed overlapping the hero's mail icon (mobile), the `boodskap/` tree label (desktop) and project card artwork (mobile). | Looks like a rendering bug and reduces legibility at the top of every screen. | Give it a translucent backdrop or blur pill, or hide it while the hero is still partly visible. |
| UX-04 | Medium | Projects terminal rows. `frontend/lib/screens/widgets/work/work_workspace_section.dart:271-291` | Rows with a GitHub or demo URL are labelled "source ↗", but tapping any row opens the in-page detail dialog. The "↗" suggests an external link. | Visitors expect GitHub and get a dialog instead. This erodes trust in the other labels. | Label every row "details →". Optionally add a separate small "source ↗" link that really opens the repository. |
| UX-05 | Medium | Semantics tree (hero, contact, dialogs) | Accessible names are duplicated or noisy: "View Resume View Resume Resume", "ranjithvijay1225@gmail.com Email", "https://github.com/Ranji-07 Opens in a new tab GitHub". Project dialogs have a stray node labelled "Alert" and the role `alertdialog`. The journey strip has an unlabelled full-width button node. | Screen reader users hear URLs and repeated words before the real label. "Alert" suggests an error. | Use the `Tooltip` `excludeFromSemantics` option, or wrap the child in `MergeSemantics` with one explicit label (for example "GitHub, opens in a new tab"). Use `Dialog` or give the `AlertDialog` a `semanticLabel` equal to the project title. Exclude the background tap target from semantics. |
| UX-06 | Medium | Keyboard Tab order, About section | Tab goes Resume, Email, GitHub, LinkedIn, Explore, View Projects, heading, skills terminal, Read more, and then through the 37 Core stack icons column by column (Python, Scala, IAM, JavaScript, AWS, Ansible, and so on) before reaching the timeline. | Keyboard users face about 37 extra stops in a confusing order before reaching Work. | Make the grid a single tab stop with arrow-key navigation (roving focus), or wrap it in a `FocusTraversalGroup` with `ReadingOrderTraversalPolicy`. Consider a "skip to projects" link. |
| UX-07 | Medium | Showcase lightbox. `frontend/web/showcase/aws-eks-cicd/index.html:423-442` | (a) Tab moves out of the open lightbox to "← Back to portfolio" and the repository links behind it, because there is no focus trap. (b) `step()` calls `open()`, which overwrites `lastFocus` with the lightbox's own button, so after pressing the arrow keys, closing does not return focus to the original thumbnail (code-confirmed). | Keyboard and screen reader users lose their place, and can interact with the page hidden behind a modal. | Set `lastFocus` only on the first open, not on step. Trap Tab inside `#lightbox`, or set `inert` on `main` while it is open. |
| UX-08 | Medium | Many controls | Targets under 44 px measured from semantics: hero Resume 102x39 (mobile 95x39); Explore and View Projects 40 px tall (mobile 36); "Read more" 113x32; skills terminal header 32 px; project rows 31 px; desktop project dialog Close 65x32; mobile sheet "Close ✕" 72x32; email dialog Close 32x32; mobile "Open all skills" 20x28. | Hard to hit on touch screens, and fails WCAG 2.5.8 at the recommended size. | Set `minimumSize: Size(48, 48)` (or `tapTargetSize: MaterialTapTargetSize.padded`) on these buttons, and add vertical padding to the tree rows. |
| UX-09 | Medium | About > "Read more" dialog. `frontend/lib/screens/about_page.dart:182-188` | The dialog has no visible close control. "Read less" is in the tree but rendered only 6 px tall, so it is clipped. Escape and an outside click do close it. | Mouse and touch users who do not think to click outside may feel stuck. | Give the dialog a visible top-right close button, or make sure "Read less" sits inside the visible area. |
| UX-10 | Medium | Resume preview. `frontend/lib/screens/resume_dialog.dart:73-99` | When `navigator.share` is not available (most desktop browsers), Share copies the text "Resume preview: open assets/assets/V_P_Ranjith_resume.pdf from the portfolio app." This is not a usable link. The Share and Download pills also float over the resume text. | A recruiter trying to forward the resume gets a meaningless clipboard string. | Copy an absolute URL (`Uri.base.resolve('assets/assets/V_P_Ranjith_resume.pdf')`) and say "Link copied". Add a solid footer behind the action pills. |
| UX-11 | Low | Contact footer and email dialog | Contact is four icons with no visible labels, and the document icon for the resume is ambiguous. The email dialog masks the address (`ran********5@gmail.com`) even though the hover tooltip and the semantics show it in full. | Recruiters want to see and copy the email address. The masking adds friction without real privacy, because the address is exposed elsewhere. | Show text labels under the icons (the `showLabels` option already exists), and show the full email address in the dialog. |
| UX-12 | Low | Journey floating detail card (`frontend/lib/screens/widgets/journey/floating_detail_card.dart`) | Card content (for example, the technology line on "Software Engineer") is cut off at the bottom with no fade or scrollbar. A 3% white fill over a 6 px blur lets the terminal behind show through. | Visitors may miss highlights or technologies. Reading takes effort over busy areas. | Add a bottom fade or a visible scrollbar. Raise the fill opacity to about 0.6 of the surface colour. |
| UX-13 | Low | Journey node labels (content) | The education node's headline is "CGPA 7" rather than the degree, the current role reads "SDE", and the certification reads "GenAI Certification". | A recruiter scanning the timeline sees a grade and abbreviations instead of a degree and a job title. | Use the degree name and full role titles as node labels, and keep the grade in the detail card. |
| UX-14 | Low | Blog terminal | All five blog entries are "Planned", and each opens a "will be published later" dialog. | The section signals unfinished work and takes space from projects. | Hide the blog until at least one post exists, or collapse it to a one-line "Notes coming soon". |
| UX-15 | Medium (needs confirmation) | Reduced motion: `journey_timeline.dart:70,222,322`, `section_skeletons.dart:29`, `shimmer_box.dart:48`, `core_stack_honeycomb.dart:65`, `skills_summary_line.dart:53,96`, `contact_page.dart:237` | These widgets check only `MediaQuery.disableAnimationsOf`. Elsewhere the app also reads the browser's `prefers-reduced-motion` through `about_motion_preference_web.dart`, which suggests the MediaQuery flag alone does not cover the browser setting on Flutter web. | If so, visitors who ask for reduced motion still get the timeline pulse and scroll animations, shimmer and marquee motion. | Use `prefersReducedMotion(context)` or the `createAboutMotionPreference()` notifier consistently. Verify with the OS setting turned on. |
| UX-16 | Medium | First load, asset weight (`frontend/build/web`) | main.dart.js is 3.1 MB, canvaskit.wasm 7 MB, hero_portrait.png 2.2 MB, about_keyboard_orange.png 1.8 MB and blog_black_typewriter.png 1.9 MB. Locally the hero text appears at 0.8 s and the portrait at about 1.1 s. On a mobile network, the hero will sit on "Hello, I'm a" for several seconds. | A slow first impression on mobile, and recruiters on 4G may bounce. | Convert the large PNGs to WebP or AVIF at display size (aim for under 300 KB each), preload the hero image, and consider the skwasm/wasm renderer or deferred loading. |
| UX-17 | Low | Hero headline | The role is a typing animation, so there are moments when the headline reads "Hello, I'm a |" with no role. | A quick glance or a screenshot can miss what he does. | Start with the first role fully typed, or show a static subtitle (for example "Software Development Engineer, Cloud and AI") under the animated line. |
| UX-18 | Low (needs confirmation) | Mobile journey card, tap-outside barrier | Once, tapping outside a pinned journey card (on the project deck) closed the card and also opened the project sheet. I could not reproduce it in two retries. The code (`journey_timeline.dart:376-386`) does use an opaque full-screen barrier. | If it happens on real touch, the visitor lands in a sheet they did not ask for. | Retest on a physical phone. If it reproduces, check the timing between `_portal.show()` and the deck's `onTapUp`. |
| UX-19 | Low (needs confirmation) | AWS EKS project dialog artwork | The header image is an e-commerce "Latest Arrivals" fashion screenshot (the deployed demo app). | Without a caption, it looks unrelated to a DevOps or EKS project. | Caption it ("Demo app deployed via the pipeline"), or use an architecture or pipeline image. |

## 5. Accessibility notes

- **Keyboard.** Every control I reached had visible focus, but the focus styles vary. Contact icons get an orange ring, while "Explore Portfolio" only gets a faint background change that is easy to miss. Escape closed the project dialog, the resume preview (after its exit animation), the About dialog and the showcase lightbox. Opening a journey card moves focus to its close button (`journey_timeline.dart:208-212`), which is good practice. The problems are the Core stack order (UX-06) and the lightbox focus trap and focus return (UX-07).
- **Screen reader names.** Most controls have names, and the journey nodes are good ("Show details for Software Engineer"). The contact and resume buttons are cluttered by tooltip text merged into the label (UX-05). The Core stack icons are named correctly, even though the visual tooltip is broken. The project sheet title is marked as a header. The showcase page has excellent semantics: landmark regions, headings, "Enlarge: ..." button names, and a lightbox with `role="dialog"` and `aria-modal="true"`.
- **Touch targets.** See UX-08. Core stack icons (48x48), social icons (56x56) and journey nodes (136x150) are comfortably large.
- **Reduced motion.** The landing page, About panels, project deck, resume dialog and scroll-to-section all honour both the platform flag and `prefers-reduced-motion`. The showcase page stops the strip animation and turns the strips into scrollable rows under `prefers-reduced-motion: reduce`. The remaining widgets are listed in UX-15.
- **Loading and error states (code review).** Each section has a matching skeleton (`section_skeletons.dart`) whose shimmer stops when animations are disabled, and a shared `SectionLoadError` with a plain message and a "Try again" button. Messages are human-readable, for example "Unable to load profile details right now." and "Work content is unavailable." One small gap: the error message has no `liveRegion` semantics, so screen readers are not told when a section fails.
- **Colour.** The main body text has good contrast. Some tiny monospaced labels (10–11 px terminal notes, "Planned", "details →") are small and muted grey, and may fall below 4.5:1 (needs confirmation with a contrast checker).

## 6. What works well

- A clear, confident hero: name, role, portrait and two obvious calls to action.
- "View Projects" scrolls smoothly and lands the heading cleanly below the top edge.
- The journey timeline hover card is smooth on desktop. The 240 ms exit grace stops flicker, and neighbours move aside instead of being covered.
- Project detail dialogs and sheets are rich and well structured, and close by Escape, outside click or the Close button.
- The resume preview looks great, and Escape and the close button behave correctly.
- The mobile honeycomb is a more discoverable stack explorer than the desktop grid, with a fixed name label.
- The showcase page is semantic, fast and keyboard-operable. Its strips pause on hover and focus, and reduced motion is respected.
- Skeletons and error states exist for every section and share one consistent retry pattern.

## 7. Top 5 recommendations

1. **Fix the Core stack tooltip overlay (UX-01).** It is a one-line constraint fix, and it removes the most visible defect on desktop.
2. **Bring back navigation and persistent resume access (UX-02, UX-03).** Re-enable the floating nav, or add a compact sticky header with a backdrop. Make the brand mark scroll to the top.
3. **Make labels honest and targets comfortable (UX-04, UX-08, UX-09).** Use "details →" for every project row and add a real "source ↗" link where one exists. Bring all close buttons and rows to at least 44–48 px, and give the About dialog a visible close button.
4. **Clean up accessible names and keyboard flow (UX-05, UX-06, UX-07).** Use one clear label per control, roving focus or a reading-order policy in the Core stack, and a focus trap plus correct focus return in the showcase lightbox.
5. **Lighten first load and polish the recruiter path (UX-16, UX-10, UX-11, UX-17).** Compress the large hero and section images, make Share copy a real URL, show the email address in full with labelled contact icons, and keep the role visible in the hero at all times.
