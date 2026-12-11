# Vextera

> **Vextera is a personal fork of Extera, made for my own use and (almost)
> entirely vibecoded with AI assistance.** It is not affiliated with or
> supported by the Extera project. Expect rough edges; use it at your own
> risk. For the real thing, use [Extera](https://source.extera.xyz/Extera/Extera).

Personal fork of [Extera](https://source.extera.xyz/Extera/Extera). App id
`de.devfin.vextera`, so it installs next to Extera on Android and Linux with
its own data folder and keyring entry.

## Branches

- `main`: exact mirror of upstream main, updated nightly by the *Sync
  upstream* workflow. Never commit to it.
- `dev` (default branch): everything of the fork, i.e. upstream plus our
  changes, branding, CI and packaging. Work goes here directly or on a
  short-lived branch that is deleted after merging. Pushing it builds the APK
  and the Arch package.

Bringing upstream changes into `dev` after a sync:

```sh
git checkout dev
git pull
git merge origin/main
git push
```

Changes stay mostly in separate files and small additions so these merges
stay easy. To contribute something upstream, branch from `main` and
cherry-pick it there.

## Icons

`branding/` holds the icons, applied at build time by the rebrand script:

- `icon.svg`: `[V]` in Dracula colors, the default icon on Android and Arch
- `icon-line.svg`: white line version in the style of Arcticons, used as the
  Android themed icon and as the "Minimal app icon" option (Settings > Style)
- `android/drawable/notifications_icon.xml` (PNGs for older Android in
  `android/notifications_icon/`): the line icon with a thicker stroke, used as
  the notification icon

## Builds

Every push to `dev` makes a release named by date (calendar versioning, Berlin
time): `v2026.12.10` for the first build of a day, then `v2026.12.10.1`,
`v2026.12.10.2` and so on. The release notes list the commits since the
previous release. The app shows the same version, and the Android version code
is the workflow run number, which only goes up.

- `vextera-arm64.apk`, signed with the `DEV_KEYSTORE_BASE64` /
  `DEV_KEYSTORE_PASSWORD` secrets (alias `dev`). Newest:
  `https://github.com/Velcorn/Vextera/releases/latest/download/vextera-arm64.apk`
- `vextera-<version>-1-x86_64.pkg.tar.zst`, built from source in an Arch Linux
  container

### Arch Linux

The `arch-repo` release is a pacman repository with the newest package. Add it
to `/etc/pacman.conf`:

```
[vextera]
SigLevel = Optional TrustAll
Server = https://github.com/Velcorn/Vextera/releases/download/arch-repo
```

Then `sudo pacman -Sy vextera` once; updates come with `sudo pacman -Syu`.
The packages are not signed: pacman trusts what this repo's CI uploads.

The branding is applied at build time by `scripts/vextera/rebrand.sh`, so the
sources stay identical to upstream. It sets the app id, name and icons, renames
the app in all translations (invites still point to upstream Extera) and points
the source, changelog, issues and update check links to this repo. Run it before building locally.
The [Vextera privacy notice](VEXTERA_PRIVACY.md) is linked in branded builds.

## Patches for dependencies

`patches/` holds fixes for third-party packages, prepared for upstream
pull requests. They are not applied to the builds. See
[patches/flutter_secure_storage_linux/README.md](patches/flutter_secure_storage_linux/README.md).

## Secrets

- `DEV_KEYSTORE_BASE64`, `DEV_KEYSTORE_PASSWORD`: APK signing
- `SYNC_TOKEN` (optional): fine-grained token with *Contents* and *Workflows*
  write access, needed when upstream changes workflow files
