# LocalRead

LocalRead is a free, open-source, local-first reading workspace for iPhone and iPad. Paste text, import a plain-text file, arrange a queue, and listen with Apple's on-device speech synthesizer. There is no account, subscription, analytics SDK, or cloud upload.

## MVP

- Paste or type text in an accessible editor.
- Import UTF-8 and Unicode plain-text files.
- Reorder a persistent reading queue.
- Play, pause, restart, move back, and advance with system speech.
- Resume from the last spoken position after relaunching.
- Choose an installed system voice and speech rate.
- Run **Read Clipboard** and **Continue Reading** from Shortcuts, Siri, or Spotlight.
- Store the entire library as a protected JSON file in Application Support.

LocalRead targets iOS 17 and uses SwiftUI, App Intents, AVFoundation, and a small Foundation-only core.

## Privacy And Cost

All reading content stays on the device. LocalRead does not include networking code or third-party dependencies. Apple's system voices are used without a LocalRead subscription. Some enhanced voices may require a separate optional download from iOS Settings, controlled by Apple.

## Architecture

```mermaid
flowchart LR
    UI[SwiftUI Features] --> W[ReadingWorkspace]
    I[App Intents] --> H[Intent Handoff]
    H --> W
    W --> S[AVSpeechSynthesizer]
    W --> C[Foundation Core]
    C --> J[Protected JSON Store]
```

- `LocalRead/Core`: portable models, queue rules, metadata, and JSON persistence.
- `LocalRead/Services`: app coordination, speech playback, and intent handoff.
- `LocalRead/Features`: library, import editor, player, and settings UI.
- `LocalRead/AppIntents`: the narrow system-facing action surface.
- `Tests/LocalReadCoreTests`: deterministic domain and persistence tests runnable without a Simulator.

More detail is in [`docs/architecture.md`](docs/architecture.md).

## Build

Requirements:

- Xcode 16 or newer
- iOS 17 SDK or newer
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.45 or newer

```bash
xcodegen generate
open LocalRead.xcodeproj
```

Select an iOS 17+ device or Simulator and run the `LocalRead` scheme. A paid Apple Developer membership is not needed for Simulator development. Installing on a personal device uses Xcode's free personal-team signing; App Store distribution requires Apple's paid developer program.

Command-line verification:

```bash
./scripts/verify.sh
```

The core test suite also runs independently:

```bash
swift test
```

## App Shortcuts

After launching LocalRead once, open the Shortcuts app and search for LocalRead:

- **Read Clipboard** opens the app, adds clipboard text to the queue, and starts reading.
- **Continue Reading** opens the app and resumes the current item.

Clipboard access may show the standard iOS paste permission prompt. LocalRead never reads the clipboard in the background without an explicit app or Shortcut action.

## Checkpoints And Rollback

Install the repository hooks once:

```bash
./scripts/install-hooks.sh
```

The pre-commit hook runs the core tests, checks staged text for common secret
patterns, and verifies the generated Xcode project is current. Ordinary commits
do not create tags. Create a checkpoint only for a clean, pushed milestone; the
script reruns full verification before creating and pushing an annotated tag:

```bash
./scripts/create-checkpoint.sh reader-alpha
```

Checkpoint tags use
`checkpoint/<purpose>/<timestamp>-<sha>`.

Restore from a checkpoint without resetting or deleting work:

```bash
./scripts/restore-checkpoint.sh
./scripts/restore-checkpoint.sh checkpoint/20260710T120000Z-abc1234
```

The restore script refuses to run with a dirty worktree and creates a new `restore/...` branch at the selected checkpoint. Existing branches and commits remain intact.

## Roadmap

- PDF and EPUB extraction using Apple frameworks.
- Sentence-level visual focus and VoiceOver rotor actions.
- Share extension for sending text from Safari and other apps.
- Optional, user-provided on-device summarization and pronunciation tools.
- Widgets and Control Center actions backed by the same intent layer.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). LocalRead is released under the MIT License.
