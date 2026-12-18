import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../api/notification_settings.dart';

/// Lucide has no brand logos, so Discord, Telegram, Slack and Pushover get a
/// stand-in that hints at what they are.
extension NotificationChannelUi on NotificationChannel {
  IconData get icon => switch (this) {
    NotificationChannel.email => LucideIcons.mail,
    NotificationChannel.discord => LucideIcons.messageCircle,
    NotificationChannel.telegram => LucideIcons.send,
    NotificationChannel.slack => LucideIcons.hash,
    NotificationChannel.pushover => LucideIcons.bellRing,
    NotificationChannel.webhook => LucideIcons.webhook,
    NotificationChannel.fcm => LucideIcons.smartphone,
  };
}
