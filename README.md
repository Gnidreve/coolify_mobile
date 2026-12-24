# Coolify Mobile

Your [Coolify](https://coolify.io) in your pocket: see what is deploying, read the logs and fix things while you are away from your desk.

![Coolify Mobile: deployments at a glance, live build logs, redeploying, adding resources, dark and light mode](.github/assets/coolify-mobile.webp)

**[Download for Android](https://github.com/Gnidreve/coolify_mobile/releases/download/latest/coolify_mobile.apk)** · Android 7.0 or newer · Coolify 4.4.0 or newer

> This is a community project, not an official Coolify app.

## What you can do

- **Follow deployments.** See the latest ones of all your applications, and watch the build log while it runs.
- **Act right away.** Deploy, redeploy, restart or stop an application, database or service.
- **Read the logs** of every running container, live.
- **Change the configuration.** Domains, environment variables, storages, health checks and scheduled tasks.
- **Add something new.** Applications from Git, a Dockerfile, Docker Compose or an image, and databases with their backups.
- **Look after the rest.** Servers, private keys, S3 storages and where Coolify sends its notifications.

It uses the same names as Coolify's web interface, so you will find your way around. Light and dark mode included.

## Get started

1. **Install the app.** Open the [download](https://github.com/Gnidreve/coolify_mobile/releases/download/latest/coolify_mobile.apk) on your phone. It does not come from the Play Store, so Android asks you once to allow the installation.
2. **Switch on the API in Coolify.** Go to **Settings > Advanced** and set **API access** to **Enabled**. If **Allowed IPs** has entries, your phone's address must be among them.
3. **Create a token.** Go to **Keys & Tokens > API Tokens** and select **New token**. The [permissions](#which-permissions-does-the-token-need) decide what the app may do.
4. **Connect.** Enter the address of your Coolify, such as `https://coolify.example.com`, and the token.

Your phone must be able to reach that address. If your Coolify is only available in a VPN, connect to the VPN first.

## Questions

### Which permissions does the token need?

| You want to | Permissions |
|---|---|
| Only look | `read` |
| Also read logs and secret values | `read:sensitive` |
| Also deploy, restart and stop | `deploy` |
| Also change and create things | `write` |
| Also delete things | `delete` |

Give it only what you need, and an expiry date. If you lose your phone, revoke the token in Coolify and the app is locked out. More in the Coolify docs: [API tokens](https://coolify.io/docs/core/security/credentials/api-tokens), [permissions](https://coolify.io/docs/api/permissions).

### Where does my token go?

It stays in the encrypted storage of your phone and is only sent to your own Coolify. There is no server in between and no tracking. Besides your Coolify, the app contacts GitHub to look for updates, and Firebase only if you set up push messages yourself.

### How do I get updates?

The app checks when it starts. If there is a new version, it downloads it and opens the installer. You have to install it to go on.

### Do I have to update the app together with Coolify?

No. The app asks your Coolify for its version and adapts to it. What your version does not have yet is hidden.

### What is missing?

- **Not in the app yet:** Sources, destinations, registries, shared variables, tags and integrations.
- **Not possible yet, because Coolify's API does not offer it:** The terminal, server metrics, creating one-click services and managing team members. The [full list](API_GAPS.md) has the details.
- **Push messages:** The app can receive them through Firebase, but no Coolify release can send them yet.
- **iPhone:** There is no download for iOS.

### Something does not work?

[Open an issue](https://github.com/Gnidreve/coolify_mobile/issues) and say which version of Coolify you use. Please remove tokens, domains and other private data from logs and screenshots first.

## Contributing

Setup, architecture and releases are described in [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[Apache 2.0](LICENSE). The bundled Geist font has its [own license](lib/assets/fonts/OFL.txt). Coolify's name and logo belong to the Coolify project.
