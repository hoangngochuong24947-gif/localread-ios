# Architecture

## Design Goals

LocalRead is designed around four constraints: no account, no network dependency, recoverable local state, and system-native accessibility. The app shell stays thin; domain rules and storage formats remain independent of SwiftUI and AVFoundation.

## Modules

### Core

`ReadingItem` stores text and progress as a UTF-16 offset. AVSpeechSynthesizer reports `NSRange` values in the same coordinate system, so emoji and other multi-unit characters can resume without invalid String indices.

`ReadingSnapshot` is the durable aggregate. It owns the library, queue ordering, current selection, and playback preferences. `normalize()` removes stale or duplicate queue IDs and repairs the current selection after decoding.

`ReadingStore` is an actor that serializes one versionable JSON document. Writes are atomic and use file protection on iOS.

### Application Services

`ReadingWorkspace` is the main-actor coordinator and the only mutable app-wide model. It translates UI actions into snapshot mutations, debounces persistence, and coordinates speech callbacks.

`SpeechController` wraps AVSpeechSynthesizer. It reports spoken UTF-16 offsets to the workspace and deliberately contains no persistence logic.

`IntentHandoffStore` provides one predictable route from App Intents into the foreground app. Intents only submit a small command; the workspace performs the domain action after launch or activation.

### User Interface

The root `TabView` owns three stable destinations: Library, Now Reading, and Settings. Feature views receive the workspace explicitly. Modal presentation uses an enum-backed sheet rather than parallel Boolean flags.

The UI uses semantic fonts, system colors, standard controls, 44-point playback targets, explicit accessibility labels, and dynamic type. Reading content remains selectable and is not placed in decorative nested cards.

## Data Flow

1. A user imports text or invokes an App Intent.
2. `ReadingWorkspace` creates or selects a `ReadingItem` in `ReadingSnapshot`.
3. The snapshot is persisted atomically through `ReadingStore`.
4. `SpeechController` speaks the remaining substring.
5. Delegate ranges update progress in memory and schedule a debounced save.
6. Completion optionally advances using the persisted queue order.

## Extension Points

- Add file parsers behind a protocol that returns title plus normalized text.
- Add summaries as a separate local artifact rather than mutating source text.
- Add a Share Extension that writes the same handoff command through an App Group.
- Migrate JSON versions inside `ReadingStore` before introducing a database.
