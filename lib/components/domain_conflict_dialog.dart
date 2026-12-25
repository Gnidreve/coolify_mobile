/// The question Coolify asks before a domain is used twice.
library;

import 'dart:convert';

import 'package:flutter/material.dart';

import '../api/coolify_api.dart';
import '../design/coolify_tokens.dart';
import 'record_dialog.dart';

/// A domain another resource already has.
typedef DomainConflict = ({String domain, String usedBy});

/// The conflicts when [error] is Coolify refusing domains that are in use,
/// otherwise empty. Repeating the request with `force_domain_override` makes
/// it take them anyway.
List<DomainConflict> domainConflictsOf(Object error) {
  if (error is! ApiException || error.code != 409) return const [];
  Object? body;
  try {
    body = jsonDecode(error.message ?? '');
  } on FormatException {
    return const [];
  }
  final conflicts = body is Map ? body['conflicts'] : null;
  if (conflicts is! List) return const [];
  return [
    for (final conflict in conflicts)
      if (conflict is Map)
        (domain: '${conflict['domain'] ?? ''}', usedBy: _usedBy(conflict)),
  ];
}

String _usedBy(Map<dynamic, dynamic> conflict) {
  final type = conflict['resource_type'] ?? 'resource';
  final service = conflict['service_name'];
  final name = conflict['resource_name'] ?? 'another $type';
  return service == null ? '$name ($type)' : '$name ($type: $service)';
}

/// Sends [body]; when its domains are in use, asks and sends it once more
/// with the override. Null when the user decided against it.
Future<T?> sendWithDomainCheck<T extends Object>(
  BuildContext context,
  Map<String, dynamic> body,
  Future<T> Function(Map<String, dynamic> body) send,
) async {
  try {
    return await send(body);
  } on ApiException catch (error) {
    final conflicts = domainConflictsOf(error);
    if (conflicts.isEmpty) rethrow;
    if (!context.mounted || !await confirmDomainConflicts(context, conflicts)) {
      return null;
    }
    return send({...body, 'force_domain_override': true});
  }
}

/// Whether to use the domains although other resources have them.
Future<bool> confirmDomainConflicts(
  BuildContext context,
  List<DomainConflict> conflicts,
) {
  final t = CoolifyTokens.of(context);
  return confirmDestructive(
    context,
    title: 'Domain already in use',
    description:
        'Only one resource will be reachable at a shared domain. Which one '
        'is unpredictable, and SSL certificates might not work.',
    action: 'Proceed anyway',
    details: [
      for (final conflict in conflicts)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            Text(
              conflict.domain,
              style: TextStyle(
                fontSize: 13,
                fontFamily: CoolifyTokens.fontMono,
                color: t.fg,
              ),
            ),
            Text(
              'Used by ${conflict.usedBy}',
              style: TextStyle(fontSize: 12, color: t.fgDim),
            ),
          ],
        ),
    ],
  );
}
