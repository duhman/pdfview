# PDFView

Read PDFs, fill forms, and sign a separate copy on your Mac.

- Search for a phrase, skim matching lines, and jump back to where you were.
- Draw, type, or import a signature. Sign a field, initial every page, or add today’s date.
- Save a flattened copy with your form entries, page sizes, rotation, links, bookmarks, and existing visible signatures.
- PDFView uses SwiftUI and Apple’s PDFKit. It runs offline with no network entitlement or telemetry. Saved signatures stay on your Mac.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/signing-dark.png">
  <img src="docs/images/signing-light.png" alt="PDFView with a three-page service agreement open, the page thumbnails in the sidebar, and a signature placed in the PDF's signature field on page 3." width="800">
</picture>

## Signing a document

1. Choose **Sign > Place Signature**. Create a signature if you haven’t saved one yet.
2. If the PDF has signature fields, choose **Show Field on Page…** to inspect an empty one, then click it to sign. Otherwise click anywhere on the page.
3. Choose **File > Save Signed Copy…** (⇧⌘E). The original stays untouched. For PDFs you unlock with a password, the copy keeps the password and print and copy restrictions by default.

To initial a document, choose **Sign > Place Initials on Every Page** (⌥⌘I). One Undo removes the whole batch.

## Install

Requires **macOS 14.2 or later**. Download the universal ZIP for Apple silicon and Intel from the [latest release](https://github.com/duhman/pdfview/releases/latest), unzip it, and move `PDFView.app` to Applications. This guide covers version 0.3.1.

The downloadable build is ad-hoc signed and not notarized. For the first launch:

| macOS version | Open PDFView |
| --- | --- |
| macOS 14 | In Finder, right-click `PDFView.app`, choose **Open**, then confirm **Open**. |
| macOS 15 or later | Try opening the app once and dismiss the alert. Open **System Settings > Privacy & Security > Open Anyway** for PDFView, authenticate if asked, and confirm **Open**. The right-click override is no longer available. |

### Set as your default PDF reader

In Finder, select a PDF and choose **Get Info > Open with > PDFView > Change All**.

If you have `duti` installed, you can also run:

```bash
duti -s com.bigmac.pdfview com.adobe.pdf all
```

## Features

### Read

- Page indicator with PDF page labels and a validated Go to Page sheet.
- A native sidebar with page thumbnails and, when the PDF has an outline, an Outline tab that selects the current section.
- Press ⌘F and type to search. **Aa** matches case. **Results** shows page numbers and matching lines in the sidebar. PDFs that restrict copying show only page numbers.
- Use Return or ⇧Return in the Find field to step through matches. VoiceOver announces the final count and each move. Escape restores the previous sidebar and returns focus to the PDF.
- Use **Go > Back** and **Forward** to revisit locations. In a narrow window, these commands stay in **Go** and the zoom controls move into the percentage menu.
- Unlock password-protected PDFs with secure entry; cancel keeps the locked reader open with an Unlock banner.
- Move between form fields with Go > Next/Previous Form Field, which reads each field’s name, kind and state; text fields open for typing, and Go > Activate Form Field (or Space or Return) toggles checkboxes and radio buttons and opens pop-up and list choices.
- Print the PDF with any placed stamps included; document print permissions are respected.
- Remember your page, scroll position and zoom for the 200 most recently read file paths.
- Single-page and two-page layouts, continuous scrolling, and full screen.
- The zoom menu shows the current percentage. Choose a preset, **Zoom to Fit** for the whole page, **Fit Width**, or **Actual Size**.

### Sign offline

- Create and edit independent signature and initials profiles by drawing, typing, or importing an image.
- Choose Signature, Initials, or Date from the Sign toolbar menu; dates use today’s date and your locale at placement time.
- Place each stamp in the PDF’s own signature fields or anywhere on a page, including the keyboard placement commands. Signatures start in Fields when the PDF has signature fields; initials and dates start in Anywhere, and each kind remembers your choice for the window. Place Signature in Next Field skips fields that already hold a stamp.
- When an action can’t do anything (a click outside every field, every field already filled, a cancelled save), the banner says why for a few seconds instead of beeping, and VoiceOver reads the same message.
- Initials and dates start at their own sizes (60 and 110 pt wide; signatures 180 pt), and the last size you resize each kind to is reused while the app is open.
- Place Initials on Every Page initials each page that has none, in one undoable step, at the position of your selected or last initials, or in the bottom-right margin.
- After each stamp the Sign menu goes back to Signature, and its commands say which kind they will place.
- Select, move, resize, delete, undo, and redo signature placements, with the mouse or the keyboard.
- Fill the PDF's form fields; a filled form can be saved as a signed copy even without a stamp.
- Get asked before closing or quitting with unsaved signatures or form entries.
- VoiceOver identifies signatures and initials by name, dates by displayed text, and every stamp by page and field or position, with Remove and Move actions.
- Save a flattened signed copy while keeping page sizes, links, and bookmarks; the original stays separate.
- Follow page-by-page save progress and cancel before the destination changes.
- Keep both profiles locally in the app's sandbox, shared across document windows; delete either one from the Sign menu.
- Overlays follow Increase Contrast, and messages use at least 12 pt text.

For encrypted sources, Save Signed Copy offers **Keep password protection**, enabled by default when PDFView knows the password. Protected copies retain the opening password's access permissions. A user password stays a user password; the copy gets a new private owner password instead of reusing the source's unknown owner credential. If PDFKit cannot reproduce the permissions, saving stops with an explanation and leaves the destination unchanged. Locked PDFs unlock only through PDFView’s own password sheet; File > Unlock… reopens it while a PDF is locked.

Signatures are **visual stamps, not certificate-based digital signatures**. They do not provide certificate identity verification or cryptographic tamper detection. Flattening puts the visible signature into the page content; it does not make the PDF tamper-proof.

### Keyboard shortcuts

Help > Keyboard Shortcuts shows this list in the app, generated from the menus.

| Shortcut | Action |
| --- | --- |
| ⌥⌘S | Start/Stop Signing |
| ⌃⇧⌘S | Place Signature (then click, or use a placement command) |
| ⌥⇧⌘I | Place Initials (then click, or use a placement command) |
| ⌥⇧⌘D | Place Date (then click, or use a placement command) |
| ⌥⌘N | Place in Next Field |
| ⌥⌘P | Place on Current Page |
| ⌥⌘I | Place Initials on Every Page |
| ⌥⌘] / ⌥⌘[ | Select Next / Previous Stamp |
| ← → ↑ ↓ | Move the selected stamp 1 pt (⇧ 10 pt, ⌘ 50 pt). A stamp you just placed leaves the arrows to scrolling until you click it or choose Select Next Stamp |
| ⌥⇧→ / ⌥⇧↑, ⌥⇧← / ⌥⇧↓ | Enlarge / shrink the selected stamp |
| ⌫ | Remove the selected stamp from the page |
| ⇧⌘E | Save Signed Copy… (File menu) |
| ⌥⇧⌘E | Share Signed Copy… |
| ⇧⌘R | Show Signed Copy in Finder |
| Esc | Cancel an export, finish signing, close Find, deselect a stamp, or close the saved banner, in that order (in the Find field, closes Find first) |
| ⌃⌘S | Show/Hide Sidebar |
| ⌘[ / ⌘] | Back / Forward |
| ⌥⌘G | Go to Page… |
| ⌥↓ / ⌥↑ | Next / Previous Page |
| ⌥⌘↑ / ⌥⌘↓ | First / Last Page (Option-arrows page even while a stamp is selected) |
| ⌥⌘→ / ⌥⌘← | Next / Previous Form Field |
| ⌥⌘↩, or Space / Return on the field just moved to | Activate Form Field: toggle a checkbox or radio button, choose from a pop-up or list, edit a text field |
| ⌘F | Open Find or select the current query |
| Return / ⇧Return | Next / previous match while typing in Find |
| ⌘G / ⇧⌘G | Next / Previous Match |
| ⌃⌘F | Enter/Exit Full Screen |
| ⇧⌘P | Page Setup… |
| ⌘P | Print |
| ⌘Z / ⇧⌘Z | Undo / redo the last stamp edit, named in the Edit menu ("Undo Add Signature"), or drawing edits while the signature canvas has focus |
| ⌘0 | Actual Size |
| ⌘9 | Zoom to Fit (whole page) |
| ⌥⌘9 | Fit Width |
| ⌘+ / ⌘− | Zoom in / out |

## Development

Use a Mac with Xcode 27.1 or later (Swift 6.4); that is the toolchain PDFView is built and tested with. No Homebrew Bash is needed.

```bash
git clone https://github.com/duhman/pdfview.git
cd pdfview
swift build
swift test
/bin/bash ./build_app.sh debug
open PDFView.app
```

To build a release bundle:

```bash
/bin/bash ./build_app.sh release
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the pinned SwiftLint and SwiftFormat setup, quality checks, icon generation, and manual verification. There is no hosted CI: run `/bin/bash scripts/ci-local.sh` before pushing. It builds both bundle configurations with `/bin/bash`, runs the tests, checks the bundle, and lints the unmodified checkout.

Signed exports freeze form values, immutable page content, and annotation properties together, then prepare, render, and validate the private copy in the background. Closing or quitting after a save proceeds only when the live stamps and form values still match the saved copy. Form baselines are captured before editing, including before the incremental field scan finishes. Locked documents have no editable work and do not request save-before-close/quit review. Viewer documents explicitly offer no writable content types; use Save Signed Copy for flattened output. Signed exports reject replacing the original file. The window retains password state only for the current PDF, offers secure unlock, and passes the save accessory’s protection choice to export. Protected export with nonzero page origins offers an unprotected copy, and only suggests Print when the source allows printing.

### Signing and notarization

Local builds use ad-hoc signing (`SIGNING_IDENTITY=-`) by default. With a Developer ID identity and an existing `notarytool` keychain profile:

```bash
SIGNING_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARIZE=true \
NOTARY_PROFILE="your-notary-profile" \
VERSION="0.3.1" \
BUILD_NUMBER="6" \
/bin/bash ./build_app.sh release
```

The script submits a ZIP, requires an Accepted result, staples and validates the app's ticket, and creates `PDFView.zip` containing the stapled app. Set `ARCHES="arm64 x86_64"` to build a universal bundle. Developer ID credentials are not needed for local ad-hoc builds.

## Documentation

- [Architecture](ARCHITECTURE.md)
- [Contributing](CONTRIBUTING.md)
- [Changelog](CHANGELOG.md)
- [Security policy](.github/SECURITY.md)

Report bugs through [GitHub Issues](https://github.com/duhman/pdfview/issues) and vulnerabilities through a [private security advisory](https://github.com/duhman/pdfview/security/advisories/new).

MIT licensed — see [LICENSE](LICENSE).
