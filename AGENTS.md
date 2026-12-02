# AI-Bopomofo fork rules

- Work only on isolated `feature/*`, `research/*`, `fix/*` or `release/*` branches.
- The canonical integration branch is `main`. Develop on the isolated branches above, then merge into `main` only with user authorization. Version history uses tags; do not create a new permanent default branch for every release.
- User-defined `X.Y.Z` version policy: X changes for architecture changes or major feature generations; Y changes for new features or fundamental behavior changes; Z changes for bug fixes, minor details and UI refinements. Reset lower components when increasing X or Y. Mac and Windows follow this rule with independent version numbers. Explicit user-selected versions take precedence; assigning a version is not authorization to create/move tags, merge or publish. See `docs/versioning.md`.
- Do not push, publish, sign with private credentials, change Kanata, or install without user authorization.
- Keep upstream copyright, source history, and traditional input behavior.
- Product identity: `org.aibopomofo.inputmethod.AIBopomofo`; internal module/target remains `McBopomofo`.
- User-facing product name: `AI注音輸入法`; keep upstream authorship and license notices.
- Prioritize Markdown-friendly half-width punctuation and explicit English input. The F number/symbol layer must work without Kanata. Keep the original phonetic display; raw `ji3` display remains deferred. Double-Shift toggling and a brief caret mode indicator are authorized. Vim/Neovim/VSCodeVim automatic switching integration has been removed at the user's request; do not reinstall it or change the user's existing editor input-method plugins. Preserve F hold symbols in direct English and ASCII composition; short Shift+F still types uppercase F.
- The user now installs updates manually on MacBook Air. Do not install or restart the local input method. After checks, copy only the installer and app to `/Users/defu/Documents/AI Bopomofo/<version>/` and push the source to the authorized personal GitHub repository edwardhome/AI-Bopomofo. Do not create a GitHub Release or draft; the user will publish manually. Preserve installed files, preferences and user dictionaries; never store credentials in project files or reports.
- Since 1.3.1, an unused F hold restores the original input exactly once on release. A layer that produced symbols and was then emptied must not restore F. Cancellation/focus/mode changes never replay into a new context. The 2.0.0 vocabulary-card branch is parked; do not merge it into this 1.3.x fix.
- Since 1.1.0, Shift+F prioritizes English initial-letter casing and never starts the F layer. Unshifted F shows a reversible marked preview on key-down; any following key before or at the hold deadline resolves as ordinary typing. Only exceeding the deadline activates the layer. Keep saved QWERTY mappings immutable within an active layer.
- In 1.4.0, the user authorizes early mapped F chords only in standard Chinese when they do not conflict with phonetic input. U/M keep their ㄧ/ㄩ continuations before the deadline; English and alternate layouts retain delayed activation. An existing isolated ㄑ may be suspended for a new F hold, but is removed only by an actual symbol insertion; unused/cancelled recovery preserves the original reading and cursor. Other incomplete syllables never enter this recovery path.
- The user authorizes Input Monitoring for the F layer. Use a passive key-up event tap only during an active F gesture, discard non-F codes immediately, and never log text or bypass macOS permission controls.
- Text assistance only sees current uncommitted composition. Keep original text first and require explicit acceptance; predictions must append without changing their prefix. Invalidate on editing, selection, focus/mode changes, and Secure Input.
- NSSpellChecker background callbacks run on arbitrary queues: explicitly use nonisolated Sendable callbacks and hop to MainActor for UI/state, rather than inheriting actor isolation from the caller.
- Local builds: `scripts/build.sh`; packaging: `scripts/package.sh`; private artifacts stay ignored.
- After the reported sound incident, use `scripts/test-headless.sh` by default. Do not launch hosted IME tests, GUI tests, audio, or change volume without resolving that restriction with the user.
- Report actual test counts in Traditional Chinese; GUI verification is separate from automated checks.
- Development baseline is Xcode 26+ and macOS 26+; runtime target is macOS 13.
- The upstream guidance below is preserved; its older environment and C++17 descriptions are historical. Current project uses C++20.

# AGENTS.md

This file provides guidance to AI coding assistants when working with code in this repository.

## Project Overview

McBopomofo (小麥注音輸入法) is a Traditional Chinese input method engine for macOS that enables users to input Traditional Chinese characters using the Bopomofo phonetic system (注音符號). The app also supports two Taiwanese Braille formats, Unicode and ASCII. The project is built with Swift (UI/state management), Objective-C++ (bridge layer), and C++ (core engine), using macOS Input Method Kit (IMK) framework.

## System Requirements

**Runtime:** macOS 10.15 (Catalina) or later

**Development:**
- macOS 14.7 or later
- Xcode 15.3 or later
- Python 3.9 (for dictionary data generation)

## Building and Running

### Xcode Project Structure

The project contains these main **targets**:
- `McBopomofo`: Main input method bundle
- `McBopomofoInstaller`: Installer app (recommended for development)
- `Data`: Dictionary data generation
- `McBopomofoTests`: Swift test suite

**Build configurations:** Debug, Release (default when building from command line)

**Available schemes:** McBopomofo, McBopomofoInstaller, Data, plus individual schemes for local packages (BopomofoBraille, CandidateUI, ChineseNumbers, FSEventStreamHelper, InputSourceHelper, NotifierUI, NSStringUtils, OpenCCBridge, SystemCharacterInfo, TooltipUI)

### Primary Development Workflow

1. Open `McBopomofo.xcodeproj` in Xcode
2. Select the **"McBopomofoInstaller"** target
3. Build (⌘+B) and run to install McBopomofo
4. The installer automatically kills and restarts the input method process

**Important:** macOS limits how many times an input method process can be killed in a single login session. If installation stops working after multiple installs, log out and log back in.

### Command-Line Build

```bash
# Build the installer
xcodebuild -project McBopomofo.xcodeproj -target McBopomofoInstaller -configuration Debug build

# Build the main input method
xcodebuild -project McBopomofo.xcodeproj -target McBopomofo -configuration Debug build

# Build dictionary data only
xcodebuild -project McBopomofo.xcodeproj -target Data -configuration Debug build
```

### Running Tests

#### Swift Tests
- Target: `McBopomofoTests` in Xcode
- Framework: XCTest with Swift `Testing` module
- Run in Xcode with ⌘+U or test navigator

#### C++ Engine Tests
```bash
cd Source/Engine
mkdir build && cd build
cmake -DENABLE_TEST=ON ..
make
ctest
# Or run directly: ./McBopomofoLMLibTest
```

The C++ tests use Google Test framework and are defined in `Source/Engine/CMakeLists.txt`.

### Dictionary Data Generation

Dictionary data must be regenerated when modifying phrase mappings or frequency data:

```bash
cd Source/Data
make all           # Generate data.txt, data-plain-bpmf.txt, associated-phrases-v2.txt
make sort          # Sort all data files using C locale
make check         # Validate data integrity
make tidy          # Clean up formatting
```

**Critical:** Both `BPMFMappings.txt` and `phrase.occ` must be sorted with C locale:
```bash
LC_ALL=C sort -o BPMFMappings.txt BPMFMappings.txt
LC_ALL=C sort -o phrase.occ phrase.occ
```

**For detailed dictionary data documentation**, see `Source/Data/AGENTS.md` which covers file formats, editing workflows, Python tools, and troubleshooting.

## GitHub Copilot Configuration

GitHub Copilot uses `.github/copilot-instructions.md` for its custom instructions. That file references this AGENTS.md for comprehensive context but includes essential guidelines inline since Copilot cannot automatically load AGENTS.md.

For GitHub Copilot-specific configuration, see:
- `.github/copilot-instructions.md` - Repository-wide Copilot instructions
- `.github/instructions/Data.instructions.md` - Path-specific instructions for Source/Data

## Architecture Overview

McBopomofo uses a three-layer architecture (Swift/Objective-C++/C++). For detailed architecture and algorithm documentation, see:
- `algorithm.md`: Comprehensive technical documentation (Chinese)
- [Wiki: 程式架構](https://github.com/openvanilla/McBopomofo/wiki/程式架構): Program architecture
- [Wiki: Gramambular 演算法](https://github.com/openvanilla/McBopomofo/wiki/程式架構_Gramambular): Gramambular algorithm

## Key Files Reference

| File | Purpose |
|------|---------|
| `Source/InputMethodController.swift` | Main IMK entry point, coordinates candidate menus and preferences |
| `Source/InputState.swift` | State machine base and all state implementations |
| `Source/KeyHandler.mm` | Objective-C++ bridge between Swift events and C++ engine |
| `Source/LanguageModelManager.mm` | Wraps C++ language model for Swift consumption |
| `Source/Engine/McBopomofoLM.cpp` | Core language model logic and unigram processing |
| `Source/Engine/Mandarin/Mandarin.cpp` | Bopomofo syllable processing and keyboard layouts |
| `Source/Engine/gramambular2/` | Text segmentation algorithms (HMM-based) |
| `Source/Data/Makefile` | Dictionary data build system |
| `Source/Data/AGENTS.md` | Comprehensive dictionary data documentation |
| `algorithm.md` | Detailed algorithm explanation (Chinese) |
| `McBopomofoTests/PreferencesTests.swift` | Example Swift Testing suite patterns |

## Development Guidelines

### General

- **Never use emoji** in code, comments, documentation, or generated content outside `Source/Data/`. Emoji are permitted only within dictionary data files in `Source/Data` where mappings include emoji.
- **Language restriction:** Use only English or Traditional Chinese. Simplified Chinese is prohibited in all documentation, comments, and reviews.
- **Date/time format:** When noting "last updated" or timestamps in documentation, always use full ISO 8601 datetime in UTC+8 timezone (e.g., `2025-10-12T14:30:00+08:00`). Use the `date` command to get the current system time and adjust to UTC+8 if needed

### Conventional Commits

- **MUST use Conventional Commits format** for all git commits and pull requests
- Format: `type(scope): description`
- Common types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`
- Examples:
  - `feat(input): add new keyboard layout support`
  - `fix(engine): correct syllable composition for edge case`
  - `docs(readme): update installation instructions`
  - `refactor(state): simplify state transition logic`
- Keep descriptions concise and in present tense
- See: https://www.conventionalcommits.org/

### Swift & AppKit

- Use `Preferences` static properties and property wrappers instead of direct `UserDefaults` access
- Localize all UI strings with `NSLocalizedString("…", comment: "")` and update `.strings` files in `Base.lproj`, `en.lproj`, `zh-Hant.lproj`
- Perform UI work on main thread; use existing helpers/notifications rather than ad-hoc dispatch queues
- Interact with engine through `KeyHandler`/`LanguageModelManager` bridges, not directly
- Keep AppKit/IMKit work in Swift classes with `private`/`fileprivate` scope

### State Machine

- Treat `InputState` subclasses as immutable; always create new state objects on transitions
- Funnel all key handling through `KeyHandler` for consistent state transitions
- Derive UI and candidate lists from state object, not scattered flags
- Extend by adding new `InputState` subclasses with explicit transitions, not booleans

### Objective-C++ Bridge

- Manage C++ object lifetimes in `.mm` files with proper `init`/`dealloc`
- Use `std::shared_ptr` when passing to C++ APIs
- Surface engine capabilities by extending bridge classes and declaring in `McBopomofo-Bridging-Header.h`
- Convert between `NSString` and `std::string` using `UTF8Helper`/`NSStringUtils`, not manual conversion
- Keep bridge methods small: forward to engine, return Foundation types

### C++ Engine

- Follow C++17 style with `std::vector`, `std::unordered_map`, `std::optional`, `std::string_view`
- Place code in existing namespaces: `McBopomofo`, `Formosa::Gramambular2`, `Formosa::Mandarin`
- Reuse blob readers (`KeyValueBlobReader`, `ParselessPhraseDB`, `PhraseReplacementMap`)
- Keep algorithms deterministic and side-effect free; logging stays in Objective-C++ layer

### Testing

- **Swift tests:** Use Swift `Testing` module with `@Suite`, `@Test`, `#expect` macros in `McBopomofoTests/`
- **C++ tests:** Add to `Source/Engine/CMakeLists.txt` in `McBopomofoLMLibTest` target, use GoogleTest
- **Mixed tests:** Use Objective-C++ (`.mm`) with bridging header for Swift-C++ interop
- Snapshot/restore `UserDefaults` in tests (see `PreferencesTests.swift`)

### Dictionary Data Modifications

For dictionary data modifications, see [Wiki: 詞庫開發說明](https://github.com/openvanilla/McBopomofo/wiki/詞庫開發說明) or `Source/Data/AGENTS.md` for detailed workflows.

## Things to Avoid

- Don't replace AppKit windows with SwiftUI or Combine; runtime depends on NSWindow/XIB
- Don't bypass the Objective-C++ bridge to access engine from Swift directly
- Don't hardcode paths to user data; use preference APIs
- Don't modify large dictionary blobs unless specifically targeting them
- Don't add generic development practices or obvious instructions

## Local Packages

The `Packages/` directory contains local Swift Package dependencies:
- `BopomofoBraille`: Taiwanese Braille conversion support for both Unicode and ASCII formats
- `CandidateUI`: Candidate window rendering
- `ChineseNumbers`: Chinese numeral conversion
- `FSEventStreamHelper`: File system monitoring
- `InputSourceHelper`: Input source management
- `NotifierUI`: User notifications
- `NSStringUtils`: String utility functions
- `OpenCCBridge`: Traditional/Simplified Chinese conversion (wraps SwiftyOpenCC)
- `SystemCharacterInfo`: Character information lookup (uses SQLite.swift)
- `TooltipUI`: Tooltip display

These are referenced directly by Xcode project, not through Package.swift.

### External Package Dependencies

The project also depends on these external Swift packages (resolved automatically by Xcode):
- `swift-toolchain-sqlite` (1.0.4): Low-level SQLite bindings from Swift toolchain
- `SQLite.swift` (0.15.4): Swift wrapper for SQLite3
- `SwiftyOpenCC` (2.0.0-beta): Swift wrapper for OpenCC (Chinese text conversion)
