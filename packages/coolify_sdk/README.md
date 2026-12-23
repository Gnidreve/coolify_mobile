# coolify_sdk

Client for the [Coolify](https://coolify.io) API that adapts to the server.

```dart
final coolify = await CoolifyApi.connect(baseUrl: url, apiToken: token);

print(coolify.server.version); // 4.7.12
final apps = await coolify.applications.listApplications();

if (coolify.server.has('GET', '/gitea-apps')) {
  // Only since Coolify 4.7.0.
}
```

`connect` fails with a `CoolifyConnectException` that says why: the server cannot be reached, refuses the token, is not Coolify, or is older than `CoolifyServer.oldest`.

A request that the connected version does not know is not sent. It throws an `UnsupportedByServerException` that names the version it needs. A server newer than `CoolifyServer.newest` counts as the newest known one; `server.isNewerThanKnown` tells.

## A new Coolify version

`python3 tool/update_api_versions.py` in the root of the repository reads the published `openapi.json` of every release and writes `lib/src/api_changes.g.dart`.
