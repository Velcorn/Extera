# Vextera

Vextera is a personal fork of Extera made for my own use, almost entirely vibe
coded with AI assistance. It is not affiliated with or supported by Extera.
Use it at your own risk.

## What differs from upstream

Vextera includes everything Extera has, plus these changes:

- Optional unified chat list with account avatars, plus account switching in Settings.
- Bottom navigation for search and settings, with the spaces rail hidden in
  column mode. The chat list also has a new-chat button in the app bar and a
  contextual mark-all-read button.
- A setting to mute notifications from bridged chats.
- Keyboard navigation for composer suggestions and an option to hide the emoji and sticker button.
- Dracula and Dracula AMOLED themes.
- Vextera branding, an optional minimal Android launcher icon, a line
  notification icon, and in-app source and changelog links to GitHub.

## Install

- Android (ARM64). [Download the APK from the latest release](https://github.com/Velcorn/Vextera/releases/latest).
- Arch Linux (x86_64). Install `vextera` from the pacman repository. See the [setup instructions](VEXTERA.md#arch-linux).

Vextera has its own app ID and installs alongside Extera.

## Building

You need Flutter and a checkout of the Matrix Dart SDK at `../matrix-dart-sdk`.
Run `scripts/vextera/rebrand.sh` before building. GitHub Actions builds and
publishes releases. See the [maintainer notes](VEXTERA.md) for details.

## Privacy and license

See the [Vextera privacy notice](VEXTERA_PRIVACY.md). Vextera is licensed under
the [AGPL-3.0](LICENSE).

## Credits

Vextera is based on [Extera](https://source.extera.xyz/Extera/Extera), which is
based on [FluffyChat](https://github.com/krille-chan/fluffychat).
