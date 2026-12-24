import 'dart:convert';

import '../../test/support/fake_coolify.dart';

/// A Coolify with nothing real in it, for pictures that go public.
///
/// One deployment runs, and gets further with every request for its log.
FakeCoolify demoCoolify() {
  var asked = 0;
  final startedAt = DateTime.now().subtract(const Duration(seconds: 48));

  Map<String, Object?> deployment(
    String uuid,
    String status,
    Duration ago,
    String message,
  ) => {
    'deployment_uuid': uuid,
    'status': status,
    'created_at': DateTime.now().subtract(ago).toUtc().toIso8601String(),
    'commit_message': message,
  };
  final running = {
    ...deployment(
      'd1',
      'in_progress',
      const Duration(seconds: 48),
      'Add gift cards to the checkout',
    ),
    'application_name': 'storefront',
  };

  Future<void> network(int ms) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  return FakeCoolify({
    'GET /version': (_) => FakeCoolify.json('4.7.13'),
    'GET /team': (_) => FakeCoolify.json({'id': 1, 'name': 'Acme'}),
    'GET /deployments': (_) async {
      await network(500);
      return FakeCoolify.json([running]);
    },
    'GET /applications': (_) async {
      await network(900);
      return FakeCoolify.json([
        _storefront,
        _api,
        {'uuid': 'a3', 'name': 'docs', 'environment_id': 3},
      ]);
    },
    'GET /deployments/applications/a1': (_) async {
      await network(300);
      return FakeCoolify.json({
        'deployments': [
          running,
          deployment(
            'd2',
            'finished',
            const Duration(hours: 3),
            'Speed up the product search',
          ),
        ],
      });
    },
    'GET /deployments/applications/a2': (_) async {
      await network(600);
      return FakeCoolify.json({
        'deployments': [
          deployment(
            'd3',
            'finished',
            const Duration(hours: 1),
            'Cache the price list',
          ),
          deployment(
            'd4',
            'failed',
            const Duration(hours: 5),
            'Bump Node to 24',
          ),
        ],
      });
    },
    'GET /deployments/applications/a3': (_) async {
      await network(800);
      return FakeCoolify.json({
        'deployments': [
          deployment(
            'd5',
            'finished',
            const Duration(hours: 8),
            'Document the webhooks',
          ),
        ],
      });
    },
    'GET /deployments/d1': (_) async {
      await network(150);
      asked++;
      // The page and the open log both ask.
      final count = (4 + asked * 7).clamp(0, _log.length);
      return FakeCoolify.json({
        ...running,
        'server_name': 'fsn1-production',
        'status': count == _log.length ? 'finished' : 'in_progress',
        'commit': '3f9c2a71b0d4e8f6a2c1',
        'git_type': 'github',
        'is_webhook': true,
        'logs': jsonEncode([
          for (var i = 0; i < count; i++)
            {
              'command': null,
              'output': _log[i],
              'type': 'stdout',
              'hidden': false,
              'timestamp': startedAt
                  .add(Duration(milliseconds: 900 * i))
                  .toUtc()
                  .toIso8601String(),
              'batch': 1,
              'order': i + 1,
            },
        ]),
      });
    },
    'GET /projects': (_) async {
      await network(300);
      return FakeCoolify.json([
        {
          'uuid': 'p1',
          'name': 'Acme Shop',
          'description': 'Storefront, API and database',
        },
        {
          'uuid': 'p2',
          'name': 'Analytics',
          'description': 'Dashboards for the team',
        },
        {'uuid': 'p3', 'name': 'Internal tools', 'description': ''},
      ]);
    },
    'GET /projects/p1/environments': (_) => FakeCoolify.json([
      {'id': 1, 'uuid': 'e1', 'name': 'production'},
      {'id': 2, 'uuid': 'e2', 'name': 'staging'},
    ]),
    'GET /projects/p2/environments': (_) => FakeCoolify.json([
      {'id': 3, 'uuid': 'e3', 'name': 'production'},
    ]),
    'GET /projects/p3/environments': (_) => FakeCoolify.json([
      {'id': 4, 'uuid': 'e4', 'name': 'production'},
    ]),
    'GET /resources': (_) => FakeCoolify.json([
      for (final (i, environment) in [1, 1, 1, 1, 2, 2, 3, 3, 4].indexed)
        {'uuid': 'r$i', 'environment_id': environment, 'type': 'application'},
    ]),
    'GET /projects/p1/*': (_) => FakeCoolify.json({
      'id': 1,
      'uuid': 'e1',
      'name': 'production',
      'applications': [_storefront, _api],
      'postgresqls': [_postgres],
      'redis': [_redis],
      'services': <Object?>[],
    }),
    'GET /applications/a1': (_) async {
      await network(250);
      return FakeCoolify.json(_storefront);
    },
    'GET /databases': (_) => FakeCoolify.json([_postgres, _redis]),
    '* /applications/a1/start': (_) async {
      await network(300);
      return FakeCoolify.json({
        'message': 'Deployment request queued.',
        'deployment_uuid': 'd1',
      });
    },
    'GET /servers': (_) async {
      await network(300);
      return FakeCoolify.json([
        _server,
        {
          'uuid': 's2',
          'name': 'nbg1-build',
          'description': 'Build server',
          'ip': '203.0.113.24',
        },
        {
          'uuid': 's3',
          'name': 'hel1-staging',
          'description': 'Staging',
          'ip': '203.0.113.57',
        },
      ]);
    },
    'GET /servers/s1': (_) async {
      await network(250);
      return FakeCoolify.json(_server);
    },
    'GET /security/keys': (_) => FakeCoolify.json([
      {
        'id': 1,
        'uuid': 'k1',
        'name': 'deploy key',
        'fingerprint': 'SHA256:ExampleExampleExampleExample',
      },
    ]),
  }, (_) => FakeCoolify.json(<Object?>[]));
}

const _storefront = {
  'uuid': 'a1',
  'name': 'storefront',
  'description': 'The shop our customers see',
  'status': 'running:healthy',
  'environment_id': 1,
  'type': 'application',
  'fqdn': 'https://shop.example.com',
  'git_repository': 'acme/storefront',
  'git_branch': 'main',
  'build_pack': 'dockerfile',
  'ports_exposes': '3000',
  'settings': {
    'is_static': false,
    'is_force_https_enabled': true,
    'is_auto_deploy_enabled': true,
  },
};
const _api = {
  'uuid': 'a2',
  'name': 'api',
  'status': 'running:healthy',
  'environment_id': 1,
  'type': 'application',
  'fqdn': 'https://api.example.com',
  'git_repository': 'acme/api',
  'git_branch': 'main',
  'build_pack': 'dockerfile',
};
const _postgres = {
  'uuid': 'db1',
  'name': 'postgres-main',
  'status': 'running:healthy',
  'environment_id': 1,
  'type': 'standalone-postgresql',
  'database_type': 'standalone-postgresql',
  'image': 'postgres:18-alpine',
};
const _redis = {
  'uuid': 'db2',
  'name': 'session-cache',
  'status': 'running:healthy',
  'environment_id': 1,
  'type': 'standalone-redis',
  'database_type': 'standalone-redis',
  'image': 'redis:8-alpine',
};
const _server = {
  'uuid': 's1',
  'name': 'fsn1-production',
  'description': 'Runs the shop',
  'ip': '203.0.113.10',
  'port': 22,
  'user': 'root',
  'private_key_id': 1,
  'proxy': {'type': 'TRAEFIK'},
  'settings': {
    'concurrent_builds': 2,
    'dynamic_timeout': 3600,
    'deployment_queue_limit': 25,
    'connection_timeout': 10,
    'server_disk_usage_notification_threshold': 80,
    'server_disk_usage_check_frequency': '0 23 * * *',
    'server_timezone': 'Europe/Berlin',
    'server_role': 'both',
    'is_terminal_enabled': true,
    'wildcard_domain': 'https://apps.example.com',
  },
};

final _log = [
  'Starting deployment of acme/storefront:main to fsn1-production.',
  'Preparing container with helper image.',
  '----------------------------------------',
  'Importing acme/storefront:main (commit sha 3f9c2a7).',
  'Building docker image started.',
  '#1 [internal] load build definition from Dockerfile',
  '#2 [internal] load metadata for docker.io/library/node:24-alpine',
  '#3 [build 1/6] FROM docker.io/library/node:24-alpine',
  '#4 [build 2/6] WORKDIR /app',
  '#5 [build 3/6] COPY package.json package-lock.json ./',
  '#6 [build 4/6] RUN npm ci',
  '#6 4.812 added 412 packages in 4s',
  '#7 [build 5/6] COPY . .',
  '#8 [build 6/6] RUN npm run build',
  '#8 1.204 vite building for production...',
  '#8 3.377 1284 modules transformed.',
  '#8 3.902 dist/index.html          1.12 kB',
  '#8 3.904 dist/assets/index.css   28.41 kB',
  '#8 3.905 dist/assets/index.js   214.73 kB',
  '#8 3.921 built in 2.71s',
  '#9 exporting to image',
  '#9 naming to acme/storefront:3f9c2a7',
  'Building docker image completed.',
  '----------------------------------------',
  'Rolling update started.',
  'New container started.',
  'Custom healthcheck found, waiting for healthy state.',
  'Attempt 1 of 10 | Healthcheck status: "starting"',
  'Attempt 2 of 10 | Healthcheck status: "healthy"',
  'New container is healthy.',
  'Removing old containers.',
  'Rolling update completed.',
];
