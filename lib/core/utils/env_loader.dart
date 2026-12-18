import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Loads the bundled `.env`, which only provides login defaults.
///
/// Release builds ship an empty `.env` (CI creates it with `touch`), and
/// flutter_dotenv throws on an empty file. That used to abort `main()` before
/// `runApp`, leaving the app on the native splash screen forever. On any
/// failure fall back to an empty environment so `dotenv.env` stays usable.
Future<void> loadEnv() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    dotenv.testLoad(fileInput: '');
  }
}
