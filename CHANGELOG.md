# Changelog

All notable changes to PDFView will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.3.1] - 2026-12-15

### Fixed
- Typing immediately after ⌘F now sends the first keystroke to Find, including when you press ⌘F again to replace an existing query.

## [0.3.0] - 2026-12-15

### Added
- Find has a Results sidebar with page numbers and matching lines, a Match Case button, and Return / Shift-Return navigation. Documents that restrict copying show page numbers only.
- Go > Back (⌘[) and Forward (⌘]) revisit reading locations. The toolbar shows the current zoom percentage and offers presets, Fit Width and Zoom to Fit.
- Show Field on Page takes you to the next empty signature field so you can inspect it before placing a stamp.

### Fixed
- ⌘F takes focus immediately. Pressing it again selects the query. Closing Find leaves any text you selected yourself intact.
- In continuous view, returning to the final page can leave a sliver of the preceding page in view. The page indicator, Zoom to Fit and keyboard stamp placement now agree on the page you see.
- Moving rapidly between form fields no longer lets a pending text edit redirect focus to a field you already left.
- Save Signed Copy keeps annotations drawn by their own appearance stream: another party's visible signature, image stamps, custom checkbox art and ink. Before, the copy redrew them from their properties, so a prior signature could vanish and custom check marks turned into PDFKit's default look

### Changed
- Narrow windows keep Find, Sign and Save visible. The sidebar takes at most a third of the window, and the zoom menu keeps the remaining controls in reach.
- Search reports “No matches” for an unsuccessful query. Large searches publish highlights in batches and load excerpts as results come into view.
- Form navigation reuses the document’s reading order. Initialling every page applies and undoes the batch in one step and reuses the same decoded artwork across pages.
- View > Zoom to Fit (⌘9) shows the whole current page; before, it fit only the page width in continuous mode and cut off the bottom. The old behaviour is View > Fit Width (⌥⌘9)
- Place Initials on Every Page scrolls to the new initials on the current page (or the next page that got some), so you can see where they went; the "Placed initials on N pages." notice stays
- The initials signing banner fits on one line at a 1000 pt window: the Place Initials on Every Page (⌥⌘I) hint moved to the banner's help tag, and VoiceOver still hears it when signing starts
- A selected stamp's outline and corner handles sit half a handle outside the stamp, so on small stamps such as a date the handles no longer cover the text; dragging a handle resizes by the pointer's travel instead of snapping the corner to the pointer
- The signature sheet's font picker reads "Style:", with the colon the "Full name:" and "Signature:" labels use
- The sidebar shows only thumbnails, without the Thumbnails/Outline switch, when the PDF has no outline, instead of opening an empty list
- Help > Keyboard Shortcuts opens tall enough to show every menu, with one aligned key column; before, a new window opened 450 pt tall and cut off Go and Sign

## [0.2.2] - 2026-10-30

Stops form entries from being written back into the original PDF, and refines keyboard, VoiceOver and save feedback.

### Changed
- Next / Previous Form Field skips read-only fields; a form with nothing editable says "This document has no form fields you can fill in."
- Landing on a checkbox, radio button, pop-up, list or button with Next / Previous Form Field gives the document keyboard focus and ends any text edit, so Space and Return act on that field instead of typing into the text field just left
- Sign > Anywhere is available only while signing; choosing it no longer starts signing
- Place Signature in Next Field (⌥⌘N), Select Next / Previous Stamp (⌥⌘] / ⌥⌘[) and Next / Previous Form Field (⌥⌘→ / ⌥⌘←) stay enabled while a document is open and say why in the banner when they can't act (locked, still opening, saving, no stamps, no editable fields) instead of beeping
- The saved banner and its announcement name the folder as an abbreviated path: "~/Documents/Contracts", "iCloud Drive/Leases", or the full path on another volume
- Activate Form Field on a push button says it can't be pressed from the keyboard, instead of asking for a click

### Added
- While placing into signature fields, the signing banner says where the next empty field is when none is on the current page ("Next field: page 3."), and VoiceOver hears it when signing starts
- After a stamp is placed, the banner says how to select it and move it with the arrow keys, matching the VoiceOver announcement; after the first initials on a multi-page PDF whose other pages have none, both also point to Place Initials on Every Page (⌥⌘I)
- VoiceOver announces a successful unlock with the page count ("Unlocked, 12 pages")
- The disabled Save Signed Copy toolbar button's help tag and VoiceOver hint say what is missing ("Place a signature or fill a field first.", or that the PDF is locked or a save is running)
- README: a short "Why PDFView instead of Preview" section before Install

### Fixed
- Edit > Undo and Redo name stamp edits again ("Undo Add Signature", "Undo Move Initials"); they read plain "Undo" after stamp edits moved to the window's undo manager
- Cancelling the Save Signed Copy panel now shows and announces "Save cancelled.", as the 0.2.1 notes describe; before, only a save cancelled after it started did
- Freeze page content and annotation values together at save, then prepare annotations in the background to keep widget-heavy exports responsive.
- Let Save write the current state after every saved stamp is deleted or saved form edits are reverted; compare unlocked forms with their baseline before the reader scan finishes.
- Offer an unprotected copy for protected PDFs with offset page origins, and suggest Print only when printing is allowed.
- Typing into a form field no longer rewrites the original PDF: macOS autosave saved the document in place with the typed values. The original is now never written; form entries and stamps only reach disk through Save Signed Copy. A read-only original no longer triggers the "file is locked" alert.
- File > Save, Save As, Duplicate, Rename and Move To are removed; Duplicate wrote an unsigned copy of a document you had just signed.

## [0.2.1] - 2026-10-30

Fixes locked PDFs reporting unsaved work, keeps print and copy restrictions on protected signed copies, and makes initials, dates and form fields faster to use from the keyboard.

### Changed
- Initials and dates start in Anywhere even when the PDF has signature fields; only signatures start in Fields, and each kind remembers its Fields/Anywhere choice for the window
- Place Signature in Next Field is disabled, with the reason, while placing initials or a date
- A just-placed stamp leaves plain arrow keys to scrolling; click it or choose Select Next Stamp (⌥⌘]) to move it with the arrows
- The save and print progress banner appears only when the work takes longer than 300 ms
- Sign menu titles: Create Initials… / Edit Initials… follow whether initials exist; Select Next / Previous Stamp replace Select Next / Previous Signature
- Move the test-only signed-copy convenience into test support and remove unused viewer/store/date-format APIs

### Added
- Banner messages instead of beeps, also read by VoiceOver: a click outside every signature field in Fields mode, every field already filled, nothing left for Place Initials on Every Page, a stamp at the page edge or size limit, and a cancelled save or print ("Save cancelled.")
- Place Initials on Every Page shortcut (⌥⌘I), named in the signing banner while placing initials
- Command-arrows move a selected stamp 50 pt
- Go > Activate Form Field (⌥⌘↩), or Space / Return on the field just moved to: toggles checkboxes, selects radio buttons, offers pop-up and list choices, and starts editing text fields; field announcements include the state ("Agree, checkbox, checked, page 2")
- Help > Keyboard Shortcuts window generated from the menu chord table, listed before the online help
- VoiceOver announcements for Escape deselecting a stamp ("Stamp deselected.") and for the unlock sheet's title and instruction when it opens

### Fixed
- Cancelling initials setup while signing returns to the previous stamp kind and placement mode instead of leaving initials active without artwork
- Locked, never-unlocked PDFs no longer show an edited dot or request close/quit review for unavailable form values
- Protected signed copies preserve the opening password's access permissions and user/owner role; reject copies whose permissions PDFKit cannot reproduce before changing the destination
- Resolve the current outline section by destination page, including image-only pages, without extracting page text

## [0.2.0] - 2026-10-30

A full native reader with offline visual signing: correct signed export, visible and editable stamps, initials and dates, password-protected copies, keyboard and VoiceOver support.

### Fixed
- Keep closing/quitting cancelled and the window edited when stamps or form values change during Save Signed Copy
- Capture initial form values before editing, including during incremental field discovery and immediately after unlock
- Return the exact form baseline captured with the exported snapshot and preserve stamp removals as unsaved work
- Render, serialize, repair geometry and validate independent export snapshots off the main actor, with cancellation and atomic replacement
- Explicitly disable unsigned document writing content types and include hidden/minimized document windows in quit review
- Cache date artwork per local day, locale and time zone; remove unused signature-storage errors

### Added
- Sign > Place Initials on Every Page: one undoable step at the selected or last initials' relative position, or the bottom-right margin; pages that already have initials are skipped and the count is announced
- Go > Next / Previous Form Field (⌥⌘→ / ⌥⌘←) reveals each form widget in reading order, announces its name, kind and page, and opens text fields for typing
- Delete Saved Initials… beside Delete Saved Signature…
- Place Signature (⌃⇧⌘S), Share Signed Copy… (⌥⇧⌘E) and Show Signed Copy in Finder (⇧⌘R) shortcuts, with a test that every menu chord is unique and avoids standard macOS chords
- VoiceOver announcements for Find results, the start of a save or print, and a wrong unlock password; the Sign toolbar menu reports Signing / Not signing
- Secure unlock on opening a locked PDF, File > Unlock… retry, and a locked-state banner after Cancel
- Sign menu and compact toolbar menu for Signature, Initials and Date; initials setup resumes pending placement
- Place Initials (⌥⇧⌘I), Place Date (⌥⇧⌘D), and Create/Edit Initials… commands
- Per-placement stamp kind, image and formatted date, including initials/date VoiceOver labels
- Form entries count as unsaved work: the close prompt names them, and a filled form can be saved without a stamp
- Quitting reviews every window with unsaved signatures or form entries (Review Changes / Discard Changes / Cancel)
- File > Share Signed Copy… and Show Signed Copy in Finder for the window's last saved copy
- Sign > Place Signature in Next Field (⌥⌘N), Place Signature on Current Page (⌥⌘P), Select Next / Previous Signature (⌥⌘] / ⌥⌘[)
- Option-Shift-arrow aspect-locked keyboard resizing for a selected stamp
- VoiceOver elements for placed stamps (signer, page, field or position) with Remove and Move actions, plus position announcements after placing and moving
- Stop Signing context menu while signing; Go to Page explains invalid input inline
- Document-scoped, memory-only password state, secure unlock sheet and save protection accessory
- Protected signed export with default-on password retention, explicit opt-out and unknown-password notice in Save Signed Copy
- Incremental, cancellable signature-field scanning shared by field placement and editable-form discovery
- Independent signature and initials profiles with legacy JSON migration and initials setup entry point
- Transparent locale-aware date stamps rendered at placement time
- Thumbnail and recursive outline sidebar, page labels, Go menu and validated Go to Page sheet
- Asynchronous Find with match count, highlights, next/previous commands and Escape dismissal
- Signed printing with PDF permission checks, auto-rotation, temporary-file cleanup and a sandbox print entitlement
- View layout commands for single/two-page and continuous modes, with separate cover-page support
- Remembered page, destination point and zoom using a hashed-path store bounded to 200 files
- Cancellable signed-copy export with page progress, main-actor yielding and duplicate-save protection
- Reader logic, PDFKit integration, print preparation and async export regression tests
- Procedurally drawn macOS app icon, bundled with PDFView, and a Swift regeneration script
- Restored `PDFViewAppTests` Swift Testing target in `Package.swift`
- Committed `Resources/PDFView.entitlements` sandbox template
- `.github/SECURITY.md` vulnerability reporting policy

### Changed
- Initials and date stamps start at 60 and 110 pt wide (signatures 180 pt), and the last resize of each kind becomes its size for the session
- The stamp kind returns to Signature after each placement or Stop Signing; menu titles name the kind they will place
- Place in Next Field skips fields that already hold a stamp and beeps and announces when none are left
- Date stamps use the system font at medium weight instead of a script face
- Save Signed Copy… and Unlock… moved to the File menu
- Undo names, the stamp context menu and VoiceOver actions say Signature, Initials or Date; the print banner says “Preparing to print…”
- Locked PDFs unlock only through the password sheet (PDFKit's own password field no longer appears); the print caption is hidden while the locked banner shows
- The document takes keyboard focus when a window opens and after unlocking; the unlock sheet focuses its password field
- A selected stamp no longer takes Option-arrows (formerly a 50 pt move), so Option-Up/Down keep turning pages; Escape deselects the stamp, then closes the saved banner
- Overlay outlines and handles thicken and darken with Increase Contrast; message text is at least 12 pt
- Save Signed Copy configures protection and original-file safety before opening the save panel
- Protected signed printing unlocks its temporary copy in memory and cleans it after use
- One signature-field scan preserves field names and restarts safely on unlock or document replacement
- Signature fields and form widgets are scanned a few pages at a time after the pages appear; page overlays redraw only when their inputs change
- The saved banner stays until closed and names the folder; the signing banner names the keyboard path
- Escape closes Find first when the Find field has focus; leaving signing is announced and focus returns to the document
- Placing before a signature exists runs the placement after setup; Place on Current Page scrolls to the stamp
- Menu names: Create Signature… (when none exists), Delete Saved Signature…, Remove Signature/Initials/Date from Page
- Thicker selection outline, larger handles and higher-contrast signature field outlines
- File > Page Setup… is back alongside Print…
- Reader sidebar uses a top segmented control, native outline selection and full-height thumbnails
- About window reads the bundled copyright; app metadata declares the Productivity category
- Verification runs locally: `scripts/ci-local.sh` builds debug and release bundles with stock `/bin/bash`, runs the tests, checks the bundle and runs pinned SwiftLint 0.65.1 / SwiftFormat 0.64.4 on the untouched checkout
- Building requires Xcode 27.1 or later (Swift 6.4), the toolchain the app is tested with
- README and CONTRIBUTING now use the real repository URL and accurate test claims
- README documents shipped reader/signing features and shortcuts, while distinguishing older downloads
- Architecture and contributor documentation describe the release target and reproducible local commands
- `build_app.sh` uses `Resources/Info.plist`, patches metadata, signs the executable with entitlements
- ARCHITECTURE.md aligned with current signing modes and test layout

### Removed
- Duplicate synchronous signature-field scan and unused profile-kind identity property
- Unused original PDF bytes, signature-store lookup wrappers and signing-mode convenience property
- Redundant StrictConcurrency upcoming-feature flags in the Swift 6 package
- GitHub Actions workflows (`ci.yml`, `quality.yml`, `release.yml`); checks and releases run locally

### Fixed
- Signature-field outlines with a yellow accent measured 2.8:1 against the page; they now reach 3.7:1 (5.7:1 with Increase Contrast)
- Long date stamps in the system font could overflow the stamp after one fit pass
- Async exports freeze form/page state before yielding, including unlocked encrypted sources
- Signed-copy destination checks reject the original by path, symlink and hard-link identity
- Finalize yields between writing, geometry repair and validation; pure geometry work runs off the main actor
- Scroll observation is scoped to the PDF clip view and outline lookups are cached per page
- Unsupported geometry fails without replacing the destination and gives normalization/reopen instructions
- Drawing strokes and clearing participate in the sheet window's native undo/redo history
- Debug packaging works with Bash 3.2; configuration parsing no longer uses Bash 4-only syntax
- Universal packaging preserves each architecture before SwiftPM can overwrite its shared product path
- Notarization submits a ZIP, requires Accepted, staples and validates the app, then rebuilds the distribution ZIP
- Install and release instructions distinguish macOS 14 right-click Open from macOS 15+ Privacy & Security > Open Anyway
- `build_app.sh` locates the SwiftPM binary via `--show-bin-path` with Products and triple-path fallbacks
- UndoManager registration uses `MainActor.assumeIsolated` for Swift 6.1 CI
- Signature store reload test avoids brittle `createdAt` equality after JSON round-trip
- CI installs SwiftLint/SwiftFormat into `.tools/` to avoid unzip LICENSE prompts
- Unit tests call `SignatureStore.saveProfile` (was stale `upsert` API)
- `AboutView` imports AppKit for `NSApp` / `NSImage`
- Security-scoped access when importing signature images and writing signed copies
- `Resources/Info.plist` minimum macOS version set to 14.2 (was 26.2)
- SwiftLint `file_header` rule disabled (sources use doc comments, not banner headers)

## [0.1.0] - 2026-10-28

First downloadable build. The app is unchanged from the 2026-09-29 modernization; this release makes it installable without Xcode.

### Added
- `PDFView-0.1.0-universal.zip` release asset, a universal binary for Apple silicon and Intel Macs, ad-hoc signed and not notarized
- README download path with the exact Gatekeeper first-launch steps
- `release.yml` workflow that builds, zips and attaches the app when a `v*` tag is pushed

### Changed
- README opens with one plain requirement line instead of a three-badge row
- `build_app.sh` and `Resources/Info.plist` default to version 0.1.0

## [1.0.0] - 2024-02-16

### Added
- Native macOS PDF reader built with SwiftUI and PDFKit
- Visual signature stamp placement and flattened export
- Local-only signature profile storage
- DocumentGroup-based app architecture for native macOS experience
- App Sandbox compliance for enhanced security
- Professional build script with code signing and notarization support
- Comprehensive test suite using Swift Testing framework
- PDF file association for default app integration

### Features
- PDF viewing via Apple PDFKit
- Visual signature workflow with draw/type/import options
- Free placement and signature field detection modes
- Undo/redo support for signature placements
- Signed copy export with flattened signatures
- Keyboard shortcuts for common operations
- Native menus and toolbar integration

### Security
- App Sandbox enabled with minimal required entitlements
- File access limited to user-selected files/folders
- Local-only signature storage (no cloud sync)
- Signed-copy export preserves document integrity

### Documentation
- Comprehensive README with build and usage instructions
- Architecture documentation for developers
- Security notes and best practices
- Distribution guides for various signing scenarios

---

## Release Notes Format

### Added
- New features

### Changed
- Changes in existing functionality

### Deprecated
- Soon-to-be removed features

### Removed
- Features removed in this version

### Fixed
- Signature-field outlines with a yellow accent measured 2.8:1 against the page; they now reach 3.7:1 (5.7:1 with Increase Contrast)
- Long date stamps in the system font could overflow the stamp after one fit pass
- Bug fixes

### Security
- Security improvements and vulnerability fixes
