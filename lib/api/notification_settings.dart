import 'api_support.dart';

/// The notification channels Coolify has. They always exist: the API only
/// reads and updates them, there is nothing to create or delete.
enum NotificationChannel {
  email('Email', 'email'),
  discord('Discord', 'discord'),
  telegram('Telegram', 'telegram'),
  slack('Slack', 'slack'),
  pushover('Pushover', 'pushover'),
  webhook('Webhook', 'webhook'),
  fcm('Firebase', 'fcm');

  const NotificationChannel(this.label, this.id);

  final String label;

  /// Path segment of `/notifications/<id>` and part of the event keys.
  final String id;

  /// Key of the master switch.
  String get enabledKey => '${id}_enabled';

  /// Suffix of the per-event switches, e.g. `deployment_failure_<suffix>`.
  String get eventSuffix => '_${id}_notifications';
}

/// How a form field is drawn.
enum NotificationFieldKind { text, secret, number, choice }

class NotificationField {
  const NotificationField(
    this.key,
    this.label, {
    this.kind = NotificationFieldKind.text,
    this.options = const {},
  });

  final String key;
  final String label;
  final NotificationFieldKind kind;

  /// For a [NotificationFieldKind.choice]: value to label, the first value
  /// stands for "not set".
  final Map<String, String> options;
}

class NotificationToggle {
  const NotificationToggle(this.key, this.label);

  final String key;
  final String label;
}

/// What can be edited per channel besides the event switches. The names come
/// from Coolify; which of them the API returns decides whether a field is
/// prefilled or write-only (secrets are never sent back).
class ChannelForm {
  const ChannelForm({this.toggles = const [], this.fields = const []});

  final List<NotificationToggle> toggles;
  final List<NotificationField> fields;
}

const _secret = NotificationFieldKind.secret;

ChannelForm channelForm(NotificationChannel channel) => switch (channel) {
  NotificationChannel.email => const ChannelForm(
    toggles: [
      NotificationToggle(
        'use_instance_email_settings',
        'Use system-wide settings',
      ),
      NotificationToggle('smtp_enabled', 'SMTP'),
      NotificationToggle('resend_enabled', 'Resend'),
    ],
    fields: [
      NotificationField('smtp_host', 'SMTP host'),
      NotificationField(
        'smtp_port',
        'SMTP port',
        kind: NotificationFieldKind.number,
      ),
      NotificationField(
        'smtp_encryption',
        'Encryption',
        kind: NotificationFieldKind.choice,
        options: {'none': 'None', 'starttls': 'StartTLS', 'tls': 'TLS / SSL'},
      ),
      NotificationField('smtp_username', 'SMTP username', kind: _secret),
      NotificationField('smtp_password', 'SMTP password', kind: _secret),
      NotificationField(
        'smtp_timeout',
        'Timeout (seconds)',
        kind: NotificationFieldKind.number,
      ),
      NotificationField('smtp_ehlo_domain', 'EHLO domain'),
      NotificationField('smtp_from_address', 'From address'),
      NotificationField('smtp_from_name', 'From name'),
      NotificationField('smtp_recipients', 'Recipient'),
      NotificationField('resend_api_key', 'Resend API key', kind: _secret),
    ],
  ),
  NotificationChannel.discord => const ChannelForm(
    toggles: [
      NotificationToggle(
        'discord_ping_enabled',
        'Critical event mention (@here)',
      ),
    ],
    fields: [
      NotificationField('discord_webhook_url', 'Webhook URL', kind: _secret),
    ],
  ),
  NotificationChannel.telegram => const ChannelForm(
    fields: [
      NotificationField('telegram_token', 'Bot API token', kind: _secret),
      NotificationField('telegram_chat_id', 'Chat ID', kind: _secret),
    ],
  ),
  NotificationChannel.slack => const ChannelForm(
    fields: [
      NotificationField('slack_webhook_url', 'Webhook URL', kind: _secret),
    ],
  ),
  NotificationChannel.pushover => const ChannelForm(
    fields: [
      NotificationField('pushover_user_key', 'User key', kind: _secret),
      NotificationField('pushover_api_token', 'API token', kind: _secret),
    ],
  ),
  NotificationChannel.webhook => const ChannelForm(
    fields: [NotificationField('webhook_url', 'Webhook URL', kind: _secret)],
  ),
  NotificationChannel.fcm => const ChannelForm(
    fields: [
      NotificationField(
        'fcm_target_type',
        'Send to',
        kind: NotificationFieldKind.choice,
        options: {'token': 'Device token', 'topic': 'Topic'},
      ),
      NotificationField('fcm_target', 'Device token or topic'),
    ],
  ),
};

/// Events in the order they are shown, with their label. Anything Coolify
/// adds later is still listed, with a label made from its key.
const _eventLabels = <String, String>{
  'deployment_success': 'Deployment success',
  'deployment_failure': 'Deployment failure',
  'deployment_commit_details': 'Include commit details in deployment emails',
  'status_change': 'Resource status changes',
  'backup_success': 'Backup success',
  'backup_failure': 'Backup failure',
  'scheduled_task_success': 'Scheduled task success',
  'scheduled_task_failure': 'Scheduled task failure',
  'docker_cleanup_success': 'Docker cleanup success',
  'docker_cleanup_failure': 'Docker cleanup failure',
  'server_reachable': 'Server reachable',
  'server_unreachable': 'Server unreachable',
  'server_disk_usage': 'Disk usage warning',
  'server_patch': 'Server patching',
  'restart_limit_reached': 'Restart limit reached',
  'image_vulnerabilities': 'Image vulnerabilities',
  'traefik_outdated': 'Traefik proxy outdated',
};

String _eventLabel(String event) {
  final known = _eventLabels[event];
  if (known != null) return known;
  final words = event.split('_').where((word) => word.isNotEmpty).toList();
  if (words.isEmpty) return event;
  return '${words.first[0].toUpperCase()}${words.first.substring(1)}'
      '${words.skip(1).map((word) => ' $word').join()}';
}

/// The event switches in [settings] as `(key, label)` pairs.
List<NotificationToggle> eventToggles(
  NotificationChannel channel,
  JsonMap settings,
) {
  final suffix = channel.eventSuffix;
  final events = <String>[
    for (final key in settings.keys)
      if (key.endsWith(suffix) && settings[key] is bool)
        key.substring(0, key.length - suffix.length),
  ];
  final order = _eventLabels.keys.toList();
  int rank(String event) {
    final index = order.indexOf(event);
    return index == -1 ? order.length : index;
  }

  events.sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : a.compareTo(b);
  });
  return [
    for (final event in events)
      NotificationToggle('$event$suffix', _eventLabel(event)),
  ];
}
