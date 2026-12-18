import 'dart:convert';

/// The client side of a Firebase project: what the app needs to register for
/// push messages. None of it is secret, the API key only identifies the
/// project. The service-account key of the Coolify server never comes here.
class FcmClientConfig {
  const FcmClientConfig({
    required this.projectId,
    required this.appId,
    required this.apiKey,
    required this.senderId,
  });

  final String projectId;
  final String appId;
  final String apiKey;
  final String senderId;

  /// A message for the first field that is wrong, or null if all are fine.
  String? validate() {
    if (projectId.trim().isEmpty) return 'Project ID is required.';
    final app = appId.trim();
    if (!app.startsWith('1:') || !app.contains(':android:')) {
      return 'App ID must look like 1:123456789:android:abc123.';
    }
    if (apiKey.trim().isEmpty) return 'API key is required.';
    if (!RegExp(r'^\d+$').hasMatch(senderId.trim())) {
      return 'Sender ID must be the numeric project number.';
    }
    return null;
  }

  FcmClientConfig trimmed() => FcmClientConfig(
    projectId: projectId.trim(),
    appId: appId.trim(),
    apiKey: apiKey.trim(),
    senderId: senderId.trim(),
  );

  Map<String, String> toJson() => {
    'projectId': projectId,
    'appId': appId,
    'apiKey': apiKey,
    'senderId': senderId,
  };

  static FcmClientConfig? fromJson(Map<String, Object?> json) {
    final projectId = json['projectId'];
    final appId = json['appId'];
    final apiKey = json['apiKey'];
    final senderId = json['senderId'];
    if (projectId is! String ||
        appId is! String ||
        apiKey is! String ||
        senderId is! String) {
      return null;
    }
    return FcmClientConfig(
      projectId: projectId,
      appId: appId,
      apiKey: apiKey,
      senderId: senderId,
    );
  }

  /// Reads the values out of a pasted `google-services.json`. The entry under
  /// `client[]` whose package name matches [packageName] is used; a project
  /// without such an app is a [FormatException] with a clear message.
  static FcmClientConfig fromGoogleServicesJson(
    String source, {
    required String packageName,
  }) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException {
      throw const FormatException('This is not valid JSON.');
    }
    if (decoded is! Map) {
      throw const FormatException('This is not a google-services.json file.');
    }

    final info = decoded['project_info'];
    final clients = decoded['client'];
    if (info is! Map || clients is! List) {
      throw const FormatException('This is not a google-services.json file.');
    }

    Map<dynamic, dynamic>? match;
    for (final client in clients) {
      if (client is! Map) continue;
      final clientInfo = client['client_info'];
      final android = clientInfo is Map
          ? clientInfo['android_client_info']
          : null;
      if (android is Map && android['package_name'] == packageName) {
        match = client;
        break;
      }
    }
    if (match == null) {
      throw FormatException(
        'No app with the package name $packageName is registered in this '
        'project.',
      );
    }

    final clientInfo = match['client_info'] as Map;
    final keys = match['api_key'];
    final apiKey = keys is List && keys.isNotEmpty && keys.first is Map
        ? (keys.first as Map)['current_key']
        : null;

    final config = FcmClientConfig(
      projectId: '${info['project_id'] ?? ''}',
      appId: '${clientInfo['mobilesdk_app_id'] ?? ''}',
      apiKey: '${apiKey ?? ''}',
      senderId: '${info['project_number'] ?? ''}',
    );
    final problem = config.validate();
    if (problem != null) {
      throw FormatException('The file is incomplete. $problem');
    }
    return config;
  }

  @override
  bool operator ==(Object other) =>
      other is FcmClientConfig &&
      other.projectId == projectId &&
      other.appId == appId &&
      other.apiKey == apiKey &&
      other.senderId == senderId;

  @override
  int get hashCode => Object.hash(projectId, appId, apiKey, senderId);
}
