import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in an in-app browser (Chrome Custom Tab on Android, Safari view
/// controller on iOS), so the user stays inside the app. Returns false when
/// the page could not be opened.
typedef DocsLauncher = Future<bool> Function(String url);

Future<bool> openDocsInApp(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.inAppBrowserView);
