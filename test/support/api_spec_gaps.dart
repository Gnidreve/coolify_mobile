/// Where Coolify's spec is wrong or incomplete, checked against Coolify's
/// source. The app may do this although the spec says otherwise; `API_GAPS.md`
/// has the same for people. `api_contract_test.dart` fails once the spec has
/// caught up with an entry.
const apiSpecGaps = <String, Set<String>>{
  'PATCH /applications/{uuid}': {
    'custom_network_aliases: unknown field',
    'custom_nginx_configuration: unknown field',
    'description: must not be null',
  },
  'PATCH /databases/{uuid}': {'description: must not be null'},
  'PATCH /servers/{uuid}': {
    'description: must not be null',
    'is_terminal_enabled: unknown field',
  },
  'POST /applications/{uuid}/envs': {
    'is_buildtime: unknown field',
    'is_runtime: unknown field',
  },
  'PATCH /applications/{uuid}/envs': {
    'comment: unknown field',
    'is_buildtime: unknown field',
    // Left out for a value the token may not read, which keeps it.
    'value: required, but missing',
  },
  'POST /applications/{uuid}/storages': {'is_host_file: unknown field'},
  // The spec has no body for the notification channels.
  'PATCH /notifications/pushover': {
    'pushover_enabled: unknown field',
    'pushover_user_key: unknown field',
  },
  'PATCH /notifications/email': {'smtp_encryption: unknown field'},
};

/// Not in any Coolify release: Firebase notifications and the permissions of
/// the token are still a fork.
const unlistedEndpoints = <String>{'/notifications/fcm', '/token'};
