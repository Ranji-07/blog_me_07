# UI Test Report: Visual Design Quality

Site: Ranjith V P portfolio (Flutter web release build at `http://localhost:8378/`) and the static showcase page (`/showcase/aws-eks-cicd/index.html`).
Tester role: UI tester (visual design). No source code was changed.

## Summary

**Verdict: Good base, but a few visible bugs need fixing before launch.**
**Score: 6.5 / 10**

The site has a strong, consistent dark look. The type is clean, the orange accent is used with restraint, and text contrast is good everywhere I measured. However, three problems are easy for a visitor to notice:

1. Hovering any icon in the About "Core stack" grid opens a huge blank panel that covers the About text and the skills terminal. The name tooltip itself does not show.
2. The floating "Ranjith V P" name in the top-left corner stays on screen while you scroll, and it has no background. It draws over buttons, icons, cards and text at every screen size.
3. On the showcase page, every screenshot tile is stretched into a tall 418 x 900 px portrait box. You only see a thin middle slice of each wide screenshot.

Fixing these three would raise the score to about 8 / 10.

## What I tested

- **Viewports:** 1440 x 900 (desktop), 820 x 1180 (tablet), 390 x 844 (mobile).
- **Pages:** the main page (Landing/hero, About, Work/projects, Journey, Contact and footer) and the AWS EKS CI/CD showcase page.
- **Method:** I used an isolated headless Chrome (its own profile, remote debugging port 9461) driven by agent-browser with session `ui`. I scrolled with the mouse wheel and took screenshots, and I hovered, clicked and used the keyboard (Tab) to check states. I cropped details with a small script and reviewed the code where it helped explain what I saw. I calculated contrast ratios from the theme colors in `frontend/lib/core/app_theme.dart` and the CSS variables in the showcase page.
- **Screenshots:** `E:\PORTFOLIO_R\.tmp\qa\testers\ui\` (for example `h-1.png` for the hover panel, `t-s2.png` and `m-s1.png` for the name overlap, `sc-d-1.png` for the showcase tiles, `j-1.png` for the Journey card, `p-1.png` for the project dialog).
- **Not tested or only partly tested:**
  - Light theme. The app is fixed to dark mode (`themeMode: ThemeMode.dark` in `main.dart`) and has no theme toggle. Light colors exist in the theme but are never shown.
  - Real touch devices. Mobile was checked with a resized desktop browser only.
  - Reduced-motion mode. I did not use media emulation because it is known to cause a configuration loop.
  - The Factory desktop browser pane could not resize or take screenshots, so I used a separate headless Chrome instead.
  - The showcase lightbox and the resume dialog were not re-checked in this run.

## Findings

| ID | Severity | Where | What I saw | Why it matters | Suggested fix |
|---|---|---|---|---|---|
| UI-01 | Critical | About > Core stack icons (desktop and tablet; mouse hover or keyboard focus) | Hovering an icon (Python, GitHub) colors the icon, but a very large empty dark panel with a border appears. It covers the About paragraph and most of the skills terminal (`h-1.png`, `h-2.png`, `h-3.png`). The name text never shows. In the code, the tooltip in `core_stack_icons.dart` (`_tooltip`) is placed in an `OverlayPortal` with no size limit, so the tooltip box stretches to fill the whole screen. | This is the main "reveal" interaction in About. It currently hides the content around it and looks broken. | Give the tooltip a loose size limit. For example, wrap the `CompositedTransformFollower` (or its child) in `Align(alignment: Alignment.topLeft, ...)` or `UnconstrainedBox`, so the box only fits the label. |
| UI-02 | High | Whole page, every viewport: the fixed "Ranjith V P" name, top-left | The name is a `Positioned` widget layered over the scrolling page (`_BrandMark` in `app_shell.dart`). It has no background. While scrolling, it draws on top of the "Explore Portfolio" button and the honeycomb icons on mobile (`m-s1.png`, `m-s2.png`), a project card (`m-s3.png`), the "Terraform / Ansible" text and the "~/projects" heading on tablet (`t-s2.png`, `t-s3.png`), and the projects tree on desktop (`d-s3.png`). | Text sitting on top of other text looks like a layout bug and makes both hard to read. | Choose one: (a) show the name only in the hero area, (b) give it a solid or blurred top bar background, or (c) fade it out after the hero. Also, the name opens an email (tooltip "Email the portfolio owner"), which visitors will not expect from a logo. |
| UI-03 | High | Showcase page, all image strips (all viewports) | Each tile is 418 x 900 px, a tall portrait shape, but the screenshots are 1440 x 900 (wide). With `object-fit: cover`, only a narrow middle slice is visible and the text in the screenshots cannot be read (`sc-d-1.png`, `sc-d-ch3.png`). Cause: the CSS sets `aspect-ratio: 16 / 10` but does not set `height: auto`, so the HTML `height="900"` attribute wins. | Screenshots are the main content of the showcase. Right now they look cropped and stretched. | Add `height: auto;` to `figure img` in `frontend/web/showcase/aws-eks-cicd/index.html`. |
| UI-04 | Medium | Journey timeline, tablet (820) and mobile (390) | The timeline scrolls sideways. On tablet, a thick gray scrollbar runs through the lower labels ("Project Intern", "GenAI Certification") and covers part of them. On mobile, the right-hand item is cut off mid-word ("Apr", "Sof", "Eng") and there is no other hint that you can scroll (`t-s2.png`, `m-s2.png`). | Labels are partly hidden and the cut-off text looks like a mistake rather than a scroll hint. | Add bottom padding below the labels so the scrollbar sits under them (or hide the scrollbar). Add edge fades and/or small arrow buttons. On mobile, consider a vertical timeline. |
| UI-05 | Medium | Journey timeline, hover on a node (desktop) | The glass detail card is see-through. The "The Journey So Far" heading and subtitle show through the card's text. The card also covers the top of the projects panel (`j-1.png`). When a node is hovered, the other nodes and labels shift sideways (for example, "CGPA 7" moves left and "Software Engineer" moves right). | Text on a busy background is harder to read, and moving content on hover feels jumpy. | Make the card background more solid (higher opacity or stronger blur). Keep node positions fixed while a card is open. |
| UI-06 | Medium | Hero buttons "Explore Portfolio" and "View Projects" (desktop and tablet) | These pill buttons sit on top of the photo (on the shirt area). The gray label text on the mid-gray photo looks low in contrast. By eye this is about 2.5-3.5 : 1 (needs confirmation with a color picker). | These are the main calls to action. They should be the easiest things on the page to see. | Add a darker or blurred background to the buttons, or make one of them a filled orange primary button. |
| UI-07 | Medium | About on mobile (390): honeycomb icon cluster | Between "Read more" and the cluster there is about 100 px of empty space. The "Python" label sits about 60 px below the cluster and then there is another large gap before the skills line (`m-s1.png`, `m-s2.png`). The label looks disconnected from the icons. | Large empty bands make the mobile page feel unfinished and push content down. | Tighten the vertical spacing and place the name label right under the cluster. |
| UI-08 | Medium | Core stack icons (desktop grid and mobile honeycomb) | The icon styles are mixed. Some are filled shapes (JS, HTML, CSS, Azure, Angular), some are thin outline icons (AWS service icons), and the visual sizes differ a lot within the same 34 px box (`c-core.png`). When GitHub is hovered, its "brand" color is near-black (about 1.1 : 1 on the page), so the icon almost disappears instead of lighting up (`h-2.png`). | The grid looks uneven, and one hover state makes its icon vanish. | Normalize the icon artwork to the same visual weight. For dark-colored brands (GitHub and similar), use a light version on hover. |
| UI-09 | Medium | Project detail dialog (desktop) | The page behind the dialog is only slightly dimmed. The orange Journey heading stays almost as bright as before (`p-1.png`). The dialog uses the same dark color as the page, and the only close control is a "Close" button at the bottom. | The dialog does not stand out clearly from the page, and the close option is easy to miss. | Use a darker overlay (for example 60-70% black), a slightly raised dialog surface, and add a close "X" in the top-right corner. |
| UI-10 | Low | Showcase sticky top bar | The bar background is 92% opaque, so headings scrolling under it show through faintly (`sc-d-ch3.png`). | Small visual noise. | Make it fully opaque or add `backdrop-filter: blur()`. |
| UI-11 | Low | Showcase, chapter labels | The orange chapter label for chapter 3 wraps onto a second line ("... ROLLOUT" on its own line) because of the wide letter spacing (`sc-d-3.png`). | Small labels look best on one line. | Shorten the label or reduce the letter spacing. |
| UI-12 | Low | About skills terminal (desktop and tablet) | The terminal has its own scroll area inside the page scroll. The last row ("EMBEDDED / IOT") is cut off by a fade. "Azure · Learning" breaks across two lines. The separators are mixed ("Shell / Bash" next to "·") (`c-about-terminal.png`). | A scroll area inside a scrolling page is easy to miss, and the wrapping looks untidy. | Let the terminal grow to fit its content, or show a clear "scroll" hint. Keep each tag on one line. |
| UI-13 | Low | Contact section (desktop and tablet) | The "Open to Work" badge floats at the far right and does not line up with the heading. The social icon row is centered under the keyboard image instead of lining up with the left text edge, and the icons are spaced very far apart on desktop (`c-contact.png`). | The alignment looks a little random next to the clean left-aligned text. | Put the badge next to the heading (or under it), and align the icon row with the text column. |
| UI-14 | Low | Mobile project carousel | Card titles are cut off with an ellipsis ("Cross-Platform Flutter Apps: Heal…") (`m-s3.png`). | Visitors cannot read the full project name without opening the card. | Allow two or three lines for titles, or use shorter titles. |
| UI-15 | Low | Work section, all viewports | About, Journey and Contact each have a large orange heading. The Work/projects area has no matching section heading (only the small "~/projects" terminal title on desktop, and nothing on mobile). | The page hierarchy is less consistent, and the Work section is harder to find when scanning. | Add a section heading in the same style (for example "Selected Work"). |
| UI-16 | Low | Card and panel borders (theme) | `borderDark` #302E2A on the #090909 background is only about 1.5 : 1. Panels and cards are hard to separate from the page, especially since all surfaces use the same color as the background on purpose. | Mostly a style choice, but faint edges make the structure harder to see on dim screens. | Brighten borders slightly (for example #3D3A35, about 2 : 1) or add a very subtle raised surface for cards. |
| UI-17 | Low (needs confirmation) | Keyboard focus | Focus rings show clearly on the hero social icons (orange circle, `f-3.png`). After a few more Tab presses, the page scrolled but I could not see which element had focus (`f-7.png`). | Keyboard users need to see where they are. | Check that every focusable element (buttons, journey nodes, project rows, links) shows the same orange ring. |
| UI-18 | Low (needs confirmation) | Hero, desktop right edge | In headless screenshots, a narrow dark band of about 10-15 px appears on the right of the hero photo. This may be a scrollbar gutter in the test browser. | If it is real, the photo does not reach the screen edge. | Check in a normal browser. If it is real, make the hero image fill the full width. |

## Contrast check (calculated from theme colors)

| Pair | Ratio | Result |
|---|---|---|
| Main text #F3F0E9 on #090909 | 17.5 : 1 | Pass |
| Muted text #A9A49A on #090909 | 8.0 : 1 | Pass |
| Orange accent #FFA85B on #090909 | 10.4 : 1 | Pass |
| Showcase muted #8F8A82 on #0B0A09 | 5.8 : 1 | Pass |
| Showcase text #ECE8E2 on #0B0A09 | 16.2 : 1 | Pass |
| Border #302E2A on #090909 | 1.5 : 1 | Faint (see UI-16) |
| GitHub hover color (near-black) on #090909 | about 1.1 : 1 | Fail (see UI-08) |

## What looks good

- **Consistent visual identity.** The near-black background, warm off-white text and one orange accent are used the same way across the app and the showcase page.
- **Typography.** Outfit for headings, Inter for body text and JetBrains Mono for labels form a clear and tidy hierarchy. Body text line length is comfortable.
- **Text contrast** is strong throughout (8 : 1 or better for body text).
- **Hero.** The black-and-white portrait with the typewriter role line looks polished at all three sizes, and the mobile layout adapts well.
- **Journey timeline (desktop).** The dotted curved line, icon nodes and glowing "Present" node look distinctive. The labels alternate above and below the line, so they do not collide.
- **Core stack reveal idea.** Gray icons that turn into their brand colors are a nice touch once the tooltip bug (UI-01) is fixed.
- **Keyboard focus ring** on hero icons is clear and uses the accent color.
- **Showcase page structure.** Chapter labels, headings, repository pills and the auto-scrolling strips (with edge fades) feel well organised. Images load lazily as you scroll.
- **Mobile contact and footer** are compact, with no blank band below the footer.

## Top 5 recommendations

1. **Fix the Core stack tooltip (UI-01).** Limit the tooltip's size so only a small label appears above the icon.
2. **Stop the floating name from overlapping content (UI-02).** Give it a background bar, or show it only on the hero.
3. **Fix the showcase image shape (UI-03).** Add `height: auto` so the screenshots show at 16:10 and stay readable.
4. **Make the Journey timeline easier to read on smaller screens (UI-04, UI-05).** Keep the scrollbar off the labels, add scroll hints, make the detail card more solid, and stop nodes from moving on hover.
5. **Strengthen the main actions and states (UI-06, UI-08, UI-09).** Make the hero buttons stand out, fix the GitHub hover color, and darken the dialog overlay and add a top close button.
