# Flutter

The chat app of this benchmark, ported to Flutter from the Nitro UI version (`../nitro-ui/`): same screen, same data, same features.

- 10,000 messages from `../data/`, with their day separators and runs by author, newest at the bottom on the first frame.
- One incoming message every second: a photo every 9 seconds, a voice note every 13, a text replayed from the history otherwise (the same sequence as the Nitro UI app).
- The list follows new messages when the reader is within 80 pt of the newest one, and otherwise keeps the reading position.
- Sending a message shows it at the bottom, from anywhere in the history. A tap on the conversation closes the keyboard.

| | |
|---|---|
| Stack | Flutter 3.50.1 (Dart 3.14, Impeller), `material_ui`, Riverpod 3 with `riverpod_generator`, `dart_mappable`, `flutter_svg`/`vector_graphics`, `clock` |
| Bundle ID | `com.magrinj.flutterApp` (`TEST_RUNNER_BENCH_APP=flutter` in `../bench/ui`) |

## How it works

- **No work at launch.** `tool/prepare_data.dart` decodes `data/messages.json` with `dart_mappable` and writes every row as a Dart constant (`lib/gen/history.dart`), with the photos' sizes (`lib/gen/photos.dart`). The rows are compiled into the app: nothing is read, parsed or measured before the first frame.
- **One list, built lazily.** The conversation is a reversed `CustomScrollView` centered below the row that was newest when it was built. Older rows grow up from the center, new ones grow down, so a new message never moves the rows above it. Only the rows on screen are built and laid out, and a row's height comes from laying it out, so neither paging nor measuring text ahead is needed, unlike the Nitro UI app.
- **Following the bottom.** As in the Nitro UI app, the list follows a message when it is mine, or when it comes in while the reader is within 80 pt of the newest row. `FollowBottomController` then moves the list to its new bottom in the layout that adds the row, so the row shows on that frame, even during a bounce, a fling or a drag. When the keyboard opens, a reader within 80 pt of the newest row is moved to it too. Sending from the history builds a new scroll view at the bottom, which lays out only the rows it shows.
- **State.** The conversation is one Riverpod notifier (`lib/src/chat/chat.dart`). Its `Conversation` value never copies or re-reads the history: this session's rows go into one list that only grows, shared by every value, each seeing its own length. A new message rebuilds only the list below the center, and each row there keeps its widget, so only the new row is built.
- **Drawing.** Icons, bubble tails and waveforms are glyphs of an icon font (`assets/fonts/app_icons.otf`). The wallpaper is compiled to `.vec` and drawn once into an image. Photos are decoded at the size they are drawn. Text lines all get the system font's height, as UIKit lays them out.

## Run

```sh
flutter run                      # debug, with Marionette (debug only)
DEVICE=<udid> scripts/device.sh  # release build, installed and launched on the iPhone
```

## Regenerate

```sh
dart run tool/prepare_data.dart          # lib/gen/history.dart and photos.dart, from ../data and assets/photos
dart run build_runner build              # Riverpod and dart_mappable code
python3 tool/outline_icons.py            # icons/, from ../nitro-ui/src/assets (needs picosvg)
dart run icon_font_generator:generator   # assets/fonts/app_icons.otf and lib/gen/app_icons.dart
dart run vector_graphics_compiler --input-dir svg --out-dir assets/vec
fgen                                     # lib/gen/assets.dart
```

The photos in `assets/photos/` are the Nitro UI app's (750 px wide at most).

## Check

```sh
flutter analyze
flutter test
```

## Differences from the Nitro UI app

- When the keyboard opens away from the bottom, the rows at the bottom of the list stay in place (the list is anchored at the bottom); the Nitro UI app keeps the rows at the top.
- No scroll indicator.
- The icons and the text field carry accessibility labels.

As in the Nitro UI app, text ignores the system text size setting.
