import 'package:flutter/foundation.dart';
import 'package:flutter_app/src/ui/chat_screen.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  // From the user. No async work before run app. It must open as fast as
  // possible.
  // No provider override (unecessary for this project)
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Chat',
    // The text field's cursor, selection and handles in iOS blue.
    theme: ThemeData(
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: Palette.blue,
        selectionColor: Palette.selection,
        selectionHandleColor: Palette.blue,
      ),
    ),
    debugShowCheckedModeBanner: false,
    home: const ChatScreen(),
  );
}
