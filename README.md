# Königsblau

[**Download the latest DMG**](https://github.com/OH-SO-Digital/koenigsblau/releases/latest) · [Deutsch](README.de.md) · [Legal notice and privacy](Resources/en.lproj/Impressum.txt) · [Apache 2.0](LICENSE)

Königsblau changes your saved Apple Preview signature from black to Royal Blue, Turquoise or Blue Black. Drop one or more signed PDFs on the app to create copies. If macOS requires permission, choose the output folder for the batch. All PDF processing stays on your Mac.

For Apple Silicon Macs running macOS 13 or later. The app follows your macOS language preferences (English or German) and switches between Light and Dark Mode. The signature card and the chaptered video tutorial are available in both languages and appearances.

## First use

A 12.5-second intro shows how to choose an ink and drop a PDF. Select **Skip** or press Escape to go straight to setup. With an existing profile or Reduce Motion enabled, the intro only plays on request. Choose **Königsblau → Watch the intro** to replay it. **Watch the tutorial** opens the step-by-step guide.

1. If you also use initials, turn on **Initials**. The right field stays grey when this switch is off. Click **Open signature card** to open the card directly in Apple Preview.
2. Click **Sign**. If the button is hidden, click **Show Markup Toolbar**. Choose a saved black signature. To create one, sign a white sheet of paper in black, select **Camera**, align your signature with the blue line and click **Done**.
3. Drag your signature into the left box. If enabled, add your initials as a separate black Preview signature in the right box. Save with **⌘S** and confirm in Königsblau. Use **Königsblau → Edit Signature Card…** to add, replace or remove initials later. The local keychain stores checksums and a small image for each mark. The trash button removes this profile after confirmation. Your saved signature in Preview and existing PDFs remain intact.

Königsblau manages one signature card automatically. Press **⌘S** in Preview to save your signature or initials. There is no filename or folder to choose.

## Recolor a PDF

Royal Blue is the default. Selecting an ink color saves it immediately for your next launch.

Use the same saved signature, initials or both in Preview, press **⌘S**, choose an ink color in Königsblau and drop your PDFs on the window or app icon. Select a thumbnail to inspect a changed page. New copies omit the document information dictionary and document-level XMP metadata. Check content, comments and attachments for personal details before sharing. Keep the original for archival use.

| Ink | File suffix |
| --- | --- |
| Royal Blue | `_sig_blue.pdf` |
| Turquoise | `_sig_turquoise.pdf` |
| Blue Black | `_sig_dark_blue.pdf` |

Existing copies are preserved by numbering subsequent files. The app recognizes only matching black vector marks from Apple Preview. It never inserts the full signature. It cannot verify identity or recognize signatures in scans and photos. Digitally signed PDFs are skipped.

### Add missing initials

Königsblau always recolors matching signatures and initials. Saved initials appear to the right of your signature. The switch below **Add initials** starts off. Your initials and their background appear gray. Turn it on to preview them in the selected ink and add them to the bottom right of eligible pages. When enabled, it applies to every document in the batch, including unsigned ones.

Pages with your signature, your initials or a recognized signature field do not receive a new stamp. A page already processed by this version is protected against repeated stamping. The app checks PDF signature widgets and common standalone labels such as “Signature” or “Unterschrift”. Scanned labels, plain lines and unusual wording may go undetected. Check the copies before sharing. The thumbnails identify newly stamped pages with **Initials added**.

## Build and test

On an Apple Silicon Mac with Xcode Command Line Tools and Python 3, run

```sh
brew install cmake ninja pkgconf jpeg-turbo
bash scripts/build.sh
bash scripts/test.sh
```

The last build line gives the staging directory. The build checks SHA-256 digests, links qpdf and libjpeg-turbo statically and bundles Sparkle 2. Test documents use synthetic paths. Set `WORK` to an absolute path to choose another build directory.

## Distribution

Private test builds have no update feed. Public builds support signed Sparkle updates after opt-in or a manual check. The app sends no usage analytics. See the [release guide](RELEASE.md) and [security notes](SECURITY.md) in German.

## Credits

© 2026 OH-SO Digital GmbH, publisher and rights holder. Written by Matthias Schrader. The application code is licensed under the [Apache License 2.0](LICENSE). See [NOTICE](NOTICE) and the bundled third-party licenses in **About Königsblau → Show licenses**.

This software is based in part on the work of the Independent JPEG Group.
