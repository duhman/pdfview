# PDFView

Search PDFs, fill in forms and save a signed copy on your Mac. PDFView works offline and leaves the original file untouched.

**[Download PDFView 0.3.1 for Mac](https://github.com/duhman/pdfview/releases/download/v0.3.1/PDFView-0.3.1-universal.zip)** · Universal ZIP for Apple silicon and Intel · macOS 14.2 or later

[Install and set as default](#install) · [Latest release notes](https://github.com/duhman/pdfview/releases/latest) · [Keyboard shortcuts](#keyboard-shortcuts) · [Build from source](#development)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/signing-dark.png">
  <img src="docs/images/signing-light.png" alt="PDFView shows six matches for “approval” in the sidebar. The last match is highlighted on the signed final page of a sample agreement." width="800">
</picture>

## Install

1. Unzip the download and drag `PDFView.app` to **Applications**.
2. Open PDFView from **Applications**. The download uses an ad hoc code signature and has no Apple notarization. If macOS blocks the first launch, proceed only if you trust the download.

   | macOS | How to open PDFView the first time |
   | --- | --- |
   | 14.2–14.x | Control-click PDFView in Finder, choose **Open**, then confirm. |
   | 15 or later | Dismiss the alert. In **System Settings > Privacy & Security**, find PDFView and click **Open Anyway**. Authenticate if asked and confirm. |

   [Apple’s guide to opening an app from an unknown developer](https://support.apple.com/guide/mac-help/mh40616/mac)

### Set as your default PDF reader

In Finder, select a PDF and press ⌘I for **Get Info**. Expand **Open with**, choose **PDFView**, then click **Change All** and confirm. [Apple’s guide to default apps](https://support.apple.com/guide/mac-help/mh35597/mac)

If you use `duti`, you can set the same preference in Terminal.

```bash
duti -s com.bigmac.pdfview com.adobe.pdf all
```

## Find a passage

Press **⌘F** and start typing. Choose **Results** to compare matching lines in the sidebar, then select one to jump to the page. Documents that restrict copying show page numbers only.

- Use **Aa** to match case. Press Return or ⇧Return in the Find field to step through matches.
- Press ⌘F again to replace your query. Escape closes Find and restores the previous sidebar.
- Use **Go > Back** (⌘[) to return to your reading position and **Forward** (⌘]) to retrace your steps.

## Fill in a form

Click a field or choose **Go > Next Form Field** (⌥⌘→). Use **⌥⌘←** to go back. Text fields are ready for typing. For a checkbox, radio button or list, press Space or Return after moving to the field.

Choose **File > Save Signed Copy…** (⇧⌘E) to save your entries, even if the form doesn’t need a signature.

## Signing a document

1. Choose **Sign > Place Signature**. Draw your signature, type your name or import an image.
2. Choose **Show Field on Page** to inspect the next empty signature field, then click the field to sign. To sign the next empty field directly, press **⌥⌘N**. If the PDF has no signature fields, click where the signature belongs.
3. Choose **File > Save Signed Copy…** (⇧⌘E) and pick a new filename. The copy keeps the page sizes, rotation, links, bookmarks and existing visible signatures.

PDFView adds **visual stamps**. Saving flattens your entries and stamps into the page content. This does not verify the signer’s identity, preserve cryptographic validity or prevent future edits.

### Initials, dates and adjustments

- Use the **Sign** menu to set up separate initials or add today’s date in your local format. Initials and dates start in **Anywhere** mode. PDFView remembers each stamp’s placement mode for the window.
- **Place Initials on Every Page** (⌥⌘I) skips pages that already have initials. One Undo removes the whole batch.
- Click a stamp or press **⌥⌘]** to select it. Drag to move it, resize it by a corner or press Delete to remove it. PDFView remembers your last size for each kind of stamp while the app is open.

## Reading and privacy

- **Navigation.** Browse page thumbnails and the document outline, jump to a page or switch between single and two-page layouts. The zoom menu includes presets, **Fit Width** and **Zoom to Fit**. PDFView remembers the page, scroll position and zoom for the last 200 file paths.
- **Accessibility.** VoiceOver announces search counts, matches, form fields and stamp positions. You can move and remove stamps with VoiceOver actions. Overlays respect Increase Contrast.
- **Local storage.** PDFView uses SwiftUI and Apple’s PDFKit. The app is sandboxed, has no network entitlement and sends no telemetry. Signature and initials profiles stay on your Mac. Delete either from the **Sign** menu.
- **Passwords.** Use **File > Unlock…** to reopen a locked PDF’s password prompt. When PDFView knows the password, **Keep password protection** is on by default for saved copies. The copy retains the opening password and its access permissions. PDFView stops the save if it can’t reproduce those permissions.
- **Saving and printing.** You can cancel an export before it replaces the destination. PDFView asks about unsaved edits before closing or quitting. Printing includes your stamps and respects the document’s print permissions.

## Keyboard shortcuts

Choose **Help > Keyboard Shortcuts** in PDFView for the built-in reference.

| Shortcut | Action |
| --- | --- |
| ⌥⌘S | Start/Stop Signing |
| ⌃⇧⌘S | Place Signature (then click, or use a placement command) |
| ⌥⇧⌘I | Place Initials (then click, or use a placement command) |
| ⌥⇧⌘D | Place Date (then click, or use a placement command) |
| ⌥⌘N | Place Signature in Next Field |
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
| ⌥⌘↩, or Space / Return on the field just moved to | Activate the selected form field |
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

Use Xcode 27.1 or later with Swift 6.4. The build scripts use the Bash included with macOS.

```bash
git clone https://github.com/duhman/pdfview.git
cd pdfview
swift build
swift test
/bin/bash ./build_app.sh debug
open PDFView.app
```

To build a release bundle for both Apple silicon and Intel, run the following command.

```bash
ARCHES="arm64 x86_64" /bin/bash ./build_app.sh release
```

Run `/bin/bash scripts/ci-local.sh` before pushing. It builds both configurations, runs the tests, verifies the bundle and checks lint and formatting. See [Contributing](CONTRIBUTING.md) for the pinned tools, manual checks and release process. [Architecture](ARCHITECTURE.md) covers the viewer, background export, password handling and file protection.

### Signing and notarization

Local builds use ad hoc signing (`SIGNING_IDENTITY=-`) by default. To notarize a universal release, use a Developer ID Application identity and an existing `notarytool` keychain profile.

```bash
ARCHES="arm64 x86_64" \
SIGNING_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARIZE=true \
NOTARY_PROFILE="your-notary-profile" \
VERSION="0.3.1" \
BUILD_NUMBER="6" \
/bin/bash ./build_app.sh release
```

The script submits a ZIP, requires an Accepted result, staples and validates the app's ticket, and creates `PDFView.zip` containing the stapled app.

## Support

[Report a bug](https://github.com/duhman/pdfview/issues/new?template=bug_report.md) with the version and build from **PDFView > About PDFView**. Use a sample PDF without personal data, passwords or real signatures.

For vulnerabilities, read the [security policy](.github/SECURITY.md) and [report privately](https://github.com/duhman/pdfview/security/advisories/new).

[Changelog](CHANGELOG.md) · [MIT license](LICENSE)
