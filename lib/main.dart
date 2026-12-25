import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/app.dart';
import 'data/state/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {
    // Runs smoothly in memory if SharedPreferences is unavailable.
  }

  runApp(
    ProviderScope(
      overrides: [
        if (prefs != null) sharedPrefsProvider.overrideWithValue(prefs),
      ],
      child: const UniMartApp(),
    ),
  );
}
