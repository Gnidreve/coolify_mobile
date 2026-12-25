# Gaps in the Coolify API

What Coolify's web UI can do and its REST API cannot, as far as this app ran into it. The list shows why something is missing in the app, and what could be contributed to Coolify.

Checked against the source of **Coolify v4.7.12** (`routes/api.php`, the controllers in `app/Http/Controllers/Api` and `openapi.json`), not against a running instance. It is not a full comparison of both: it grows with what the app needs.

## Keeping this list

- Add a gap when you find it, after checking the route and the controller. A missing entry in `openapi.json` alone is a [gap in the spec](#gaps-in-the-spec), not in the API.
- Each entry says what the API lacks and what the app does instead.
- When Coolify closes a gap, delete the entry in the commit that uses the new endpoint.
- After a Coolify update, check the entries again and change the version above.

## No endpoint at all

| Area | What the web UI has | In the app |
|---|---|---|
| Terminal | A shell on servers and in containers | Missing |
| Metrics | CPU and memory charts of servers and resources. The MCP server has `get_server_metrics`, REST has nothing | Missing |
| Team | Inviting members, changing roles, removing members. The API only reads members | Members are shown, with a link to the page in Coolify |
| API tokens | Creating, changing, pausing and revoking them | Missing |
| Permissions of the token in use | The permissions of each token under **Keys & Tokens > API Tokens** | Asks `GET /token`, which only a fork has so far. Without it nothing is locked, and Coolify refuses the request |
| Instance settings | Everything except email (`/settings/email`) | Missing |
| Gitea and Forgejo sources | Creating, changing and deleting them. The API only lists them | Shown, without a way to change them |
| Connecting a source | The setup at GitHub, GitLab, Gitea or Forgejo ends in the browser. `POST /github-apps` needs an app that already exists there | A link to the page in Coolify |
| State of a GitLab source | "Connected" or "Setup required". `GET /gitlab-apps` leaves out what it is derived from | No state |
| Settings of an integration token | The base URL, client ID, namespace and timeout of a secret manager. The API takes them but never returns them | Empty when editing; what stays empty is kept |
| Project icon | Uploading one | Every project gets the same icon |

## Creating resources

| Gap | In the app |
|---|---|
| **GitLab App as a source.** There is no `POST /applications/private-gitlab-app`, and no endpoint lists the repositories or branches of a GitLab App. | Not offered |
| **Gitea repositories and branches.** `POST /applications/private-gitea-app` exists, but only GitHub Apps can list repositories and branches. | Typed by hand |
| **Gitea sources.** `GET /gitea-apps` is the only route: they cannot be created, changed or deleted. | Missing |
| **Smart scan.** The web UI looks into a repository and suggests the build pack and its settings. | Missing |
| **Branch of a pasted link.** The web UI asks the Git host which part of `…/tree/feature/x/apps/web` is the branch. | Takes the first segment; a branch with a slash has to be corrected |
| **One-click service catalog.** No endpoint lists the templates with description, category and logo. The MCP server has `list_service_templates`. `POST /services` with an invalid type answers with `valid_service_types`, which are only the names. | Services cannot be created |

## Applications, databases and services

| Gap | In the app |
|---|---|
| **Emptying encoded fields.** `custom_labels` and the database configurations (`postgres_conf`, `redis_conf`, …) must be valid base64, which rejects an empty value and `null`. | Says that the field cannot be emptied |
| **Emptying other fields.** `limits_cpuset` and the containers of the pre- and post-deployment command can be emptied in the web UI. The API refuses `null` there, as for limits, health checks and Git fields, which always need a value. | Says that the field must not be empty |
| **SPA switch.** The web UI rewrites the Nginx configuration when "SPA" changes. The API only stores the flag, and a saved configuration still wins at deployment. | Empties the configuration when the site type changes, so the default for the new type applies |
| **Reloading the Compose file.** Coolify loads it when the application is created. No endpoint reads it from the repository again; the web UI has a button for it. | Missing |
| **Undeployed changes.** The web UI shows that the saved configuration differs from the running one. The API does not tell. | Missing |
| **Deployment history of all applications.** `GET /deployments` only has queued and running ones. The history exists per application. | The dashboard shows the running ones at once and fills in the rest with one request per application |
| **New log lines only.** `GET /deployments/{uuid}` always sends the whole log; there is no offset, `since` or stream. | The open log of a running deployment loads all of it every two seconds, only while the sheet is open and the app is visible |
| **Containers of an application.** No endpoint lists them. `GET /applications/{uuid}/logs` takes a `service_name`, and answers with the first running container without one. | One log per service of the compose file, without the state of its container. Several containers of one service show only the first |
| **Resource counts of an environment.** `GET /projects/{uuid}/environments` has only id, name and UUID. | Loads all of `GET /resources` and counts |

## Environment variables

| Gap | In the app |
|---|---|
| **Renaming.** `PATCH …/envs` finds the variable by its `key`, so the key cannot change. | The name is fixed after creation |
| **Variables of a Compose file.** The web UI refuses to delete a variable the Compose file uses. The API deletes it. | Does not warn yet |
| **Use of shared variables.** The web UI shows how many resources use a shared variable, and references to missing ones. | Missing; renaming and deleting warn in general terms |

## Tags

| Gap | In the app |
|---|---|
| **Resources of a tag.** Only `GET /applications` takes a `tag`. For services and databases, every one has to be asked for its tags. | One request per service. Databases are left out, as in the web UI |

## Scheduled tasks

| Gap | In the app |
|---|---|
| **Paging of executions.** `GET …/executions` always sends every run with its full output. | Loads all, shows the first 20 |

## Servers and keys

| Gap | In the app |
|---|---|
| **Key of a server.** A server is changed with `private_key_uuid`, but the answer only has the numeric `private_key_id`. | Looks the key up in the list of all keys |
| **Generating keys.** The web UI creates ED25519 and RSA keys. `POST /security/keys` needs a finished private key. | Keys can only be pasted |

## Storage for backups

| Gap | In the app |
|---|---|
| **Checking before saving.** The web UI tests the connection first and saves only when it works. The API can only validate a saved storage. | Saves, then validates. Wrong credentials are saved too, and the storage is "Not usable" until they are fixed |
| **Resources of a storage.** No endpoint lists the backup schedules that use a storage. | Missing; deleting warns in general terms |
| **Backups of databases inside a service.** `/databases/{uuid}/backups` only finds standalone databases. | Missing |
| **Downloading a backup.** | Missing |
| **Keeping the files of a deleted schedule.** The web UI asks whether to delete the archives on the server. `DELETE …/backups/{uuid}` always deletes them when the server is reachable. | Says so before deleting |
| **Upload per storage.** With several storages the web UI shows for each one whether the upload worked. The API only has one `s3_uploaded` for all. | Shows "S3" or "S3 failed" |
| **Cleaning up the history.** "Clean failed backups" and "Clean deleted entries" have no endpoint. | Entries are deleted one by one |
| **Paging of executions.** `GET …/backups` sends every schedule with every run and its output. | Loads all, shows the first 20 |
| **SFTP host key.** It cannot be reset after the server got a new one. | Missing |

## Gaps in the spec

The tests check every request against the published spec. What it gets wrong is listed for them in `test/support/api_spec_gaps.dart`, and `test/api_contract_test.dart` fails when Coolify has closed one.

The API can do this, but `openapi.json` does not say so. The generated client in `lib/api/generated` cannot be used there, so `lib/api/coolify_api.dart` sends or reads the request by hand.

| Endpoint | Missing in the spec |
|---|---|
| `POST` and `PATCH …/envs` | `comment`; for applications also `is_buildtime` and `is_runtime` |
| `PATCH /applications/{uuid}` | `custom_network_aliases`, `custom_nginx_configuration`, `static_image`, `health_check_type`, `health_check_command`, `is_http_basic_auth_enabled`, `http_basic_auth_username`, `http_basic_auth_password` |
| `PATCH /servers/{uuid}` | `is_terminal_enabled` |
| `POST …/storages` | `is_host_file` |
| `PATCH …/envs` | That `value` may be left out |
| `PATCH` of applications, databases and servers | Which fields may be `null`, such as `description` |
| `PATCH /notifications/{channel}` | The request body |
| `GET /databases/{uuid}/backups` | The response, described as "very complex" |
| `GET /notifications/{channel}` | The response |
| `GET /servers/{uuid}` | `private_key_id` |
| `GET /applications/{uuid}` | `restart_limit_reached` and `container_present`, which decide between "Deploy" and "Retry deployment" |

## Not a gap

Looks like a limit of the API, but is not:

- **Commands, Compose files and secrets that are empty:** the token lacks `read:sensitive`. That is intended.
