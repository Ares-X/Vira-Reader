<p align="center"><strong>English</strong> &nbsp; · &nbsp; <a href="README.zh-CN.md">简体中文</a> &nbsp; · &nbsp; <a href="README.zh-TW.md">繁體中文</a> &nbsp; · &nbsp; <a href="README.ja.md">日本語</a></p>

<a href="https://ares-x.github.io/Vira-Reader/"><img src="docs/images/vira-cover.png" width="100%" alt="Vira Reader · macOS 13+ · Apple silicon"></a>

<p align="center"><strong>A free, open-source Mac app for books, comics, PDFs, images and Markdown.</strong></p>

<p align="center">
  <a href="https://github.com/Ares-X/Vira-Reader/releases/latest"><strong>↓ Download for Mac</strong></a>
  &nbsp; · &nbsp; <a href="https://ares-x.github.io/Vira-Reader/">Website</a>
  &nbsp; · &nbsp; <a href="#supported-formats">Supported formats</a>
  &nbsp; · &nbsp; <a href="https://github.com/Ares-X/Vira-Reader/releases">Release notes</a>
  &nbsp; <a href="https://github.com/sponsors/Ares-X"><img align="absmiddle" src="https://img.shields.io/badge/Sponsor-444c56?style=flat&amp;logo=githubsponsors&amp;logoColor=ff80b5" alt="Sponsor"></a>
</p>

## Install and start reading

1. Download the app ZIP ending in **-macOS-arm64.zip** from the [latest release](https://github.com/Ares-X/Vira-Reader/releases/latest).
2. Unzip it and move **Vira Reader.app** to **Applications**.
3. Open the app and press **⌘O** or drop in a file. Use **⌘F** to search its text.

The app uses the maintainer’s self-signed **Ares-X Code Signing** certificate and has no Apple notarization. If macOS blocks the first launch and you trust the download, choose **System Settings → Privacy & Security → Open Anyway**. [Apple’s instructions](https://support.apple.com/en-us/102445)

Use **Help → Check for Updates** to get new versions through Sparkle, or enable automatic checks in Settings. The release page includes SHA-256 checksums and corresponding source code.

## Reading and editing

<table>
  <tr><th align="left" width="160">Pick up a book</th><td>Use native Mac windows or tabs, and return to recent files and saved reading positions.</td></tr>
  <tr><th align="left" width="160">Adjust the layout</th><td>Read one page at a time, scroll continuously or view a spread. Choose among five built-in themes or customize colors. Adjust the font, line spacing, and margins for reflowable text.</td></tr>
  <tr><th align="left" width="160">Find a passage</th><td>Use full-text search, contents, thumbnails, and bookmarks. Browse comic archives by their folder structure and preview EPUBs and comics in Finder with Quick Look.</td></tr>
  <tr><th align="left" width="160">Edit a PDF</th><td>Fill forms, add annotations, extract or merge pages, and save changes after choosing <strong>Enable Editing</strong>. <strong>Save a Copy</strong> preserves editable forms and annotations. <strong>Export PDF</strong> creates a static copy.</td></tr>
  <tr><th align="left" width="160">Listen or print</th><td>Use macOS speech for text or selections and the system print panel for printing. Available actions depend on the file format and permissions.</td></tr>
  <tr><th align="left" width="160">Ask Document</th><td>Ask questions using a configured AI command-line tool. The selected provider may receive the document text.</td></tr>
</table>

[Reading controls and shortcuts](docs/READER_CONTROLS.md) · [SyncTeX integration](docs/SYNCTEX.md) · [Sample Markdown document](docs/demos/Reading-Notes.md)

<details>
<summary>Reader views and themes</summary>

<picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/reader-dark.png">
    <img src="docs/images/reader-light.png" width="850" alt="Vira Reader showing a Markdown document beside its table of contents">
  </picture>

![Five built-in reading themes](docs/images/themes.png)

![Vira Reader Home showing a recent document](docs/images/home-light.png)

</details>

## Supported formats

| Type | Formats |
| --- | --- |
| PDF and fixed pages | PDF, XPS / OXPS, SVG, DjVu |
| Ebooks | EPUB, MOBI, AZW, PRC, FB2 / compressed FB2 |
| Comics and images | CBZ, CBR, CB7, CBT, image folders; common image formats including GIF, TIFF and JPEG XL |
| Text and web | Markdown, HTML / XHTML, CHM, TXT and related plain text, TCR |
| Other compatible formats | PDF-compatible AI, P7M envelopes, LIT |
| Requires additional software | PostScript / EPS: install Ghostscript separately |

Format support depends on the file variant. Text search in scanned pages requires an existing text layer. OCR and DRM removal are unavailable.

[Format and engine coverage](docs/SUMATRA_ENGINE_PARITY.md) · [Markdown rendering](docs/MARKDOWN_RENDERER_DECISION.md) · [Scanned PDF display](docs/SCANNED_PDF_DISPLAY.md)

<details>
<summary><strong>Build from source</strong></summary>

You’ll need macOS, the Apple Swift toolchain and macOS SDK, and CMake. The first build downloads pinned native dependencies and Sparkle.

```sh
git clone https://github.com/Ares-X/Vira-Reader.git
cd Vira-Reader
./scripts/build-app.sh --release
open "dist/Vira Reader.app"
```

Use `./scripts/run-dev.sh` to build and launch a development copy. Local builds are ad-hoc signed. [Local checks](scripts/check-source.sh) · [Release procedure](docs/RELEASE_ACTIONS.md)

</details>

## Contribute and translate

Share your macOS and Vira Reader versions, file format, and steps to reproduce a problem. Include a shareable sample if possible. [Report a bug or suggest a feature](https://github.com/Ares-X/Vira-Reader/issues)

The app offers 14 interface language and region options. Native-speaker reviews are welcome. Keep all four README editions in sync when changing shared information. [Language support](docs/LANGUAGE_SUPPORT.md)

<!-- community-contributors:start -->
## Community contributors

Thanks to everyone improving Vira Reader through issue reports, code, and reviews. This list is automatically generated from eligible GitHub issues and merged pull requests. See the [recognition rules](docs/COMMUNITY_CONTRIBUTORS.md).

| Contributor | Contributions |
| --- | --- |
| <a href="https://github.com/HomeStarRunnerTron"><img src="https://github.com/HomeStarRunnerTron.png?size=80" alt="@HomeStarRunnerTron" width="40"></a> [@HomeStarRunnerTron](https://github.com/HomeStarRunnerTron) | 📝 [Issue #31](https://github.com/Ares-X/Vira-Reader/issues/31) [Issue #42](https://github.com/Ares-X/Vira-Reader/issues/42) [Issue #68](https://github.com/Ares-X/Vira-Reader/issues/68) [Issue #69](https://github.com/Ares-X/Vira-Reader/issues/69) [Issue #82](https://github.com/Ares-X/Vira-Reader/issues/82) [Issue #118](https://github.com/Ares-X/Vira-Reader/issues/118) [Issue #137](https://github.com/Ares-X/Vira-Reader/issues/137) [Issue #158](https://github.com/Ares-X/Vira-Reader/issues/158) [Issue #165](https://github.com/Ares-X/Vira-Reader/issues/165) [Issue #191](https://github.com/Ares-X/Vira-Reader/issues/191) |
| <a href="https://github.com/2924661311"><img src="https://github.com/2924661311.png?size=80" alt="@2924661311" width="40"></a> [@2924661311](https://github.com/2924661311) | 📝 [Issue #48](https://github.com/Ares-X/Vira-Reader/issues/48) [Issue #74](https://github.com/Ares-X/Vira-Reader/issues/74) |

<!-- community-contributors:end -->

## License and acknowledgments

New Vira Reader code is licensed under **[AGPL-3.0-or-later](LICENSE)**. Upstream and ported components retain their own licenses and copyright notices; see [THIRD_PARTY.md](THIRD_PARTY.md) for sources, versions and licenses.

Inspired by [SumatraPDF](https://github.com/sumatrapdfreader/sumatrapdf), Vira Reader reuses MuPDF and parts of SumatraPDF's document handling with a SwiftUI and AppKit interface. Thanks to [MuPDF](https://mupdf.com/) and the other upstream projects. Vira Reader is independently developed; the [reference notes](docs/SUMATRA_PARITY.md) describe feature coverage and remaining differences.
