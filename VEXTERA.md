# Vextera

Personal fork of [Extera](https://src.extera.xyz/Extera/Extera). App id
`de.devfin.vextera`, so it installs next to Extera on Android and Linux with
its own data folder and keyring entry.

## Branches

- `main`: exact mirror of upstream main, updated by the *Sync upstream*
  workflow. Never commit to it.
- `feature/*`, `fix/*`: one branch per change, based on `main`, kept
  upstreamable (no vextera branding).
- `fork/vextera`: fork-only files (this file, CI, rebrand script, packaging).
- `dev` (default branch): `main` + every feature branch + `fork/vextera`.
  Pushing it builds the APK and the Arch package.

Rebuilding `dev` after an upstream sync:

```sh
git fetch origin
git checkout -B dev origin/main
git merge --no-edit origin/fork/vextera origin/fix/linux-keyring \
  origin/feature/multi-account origin/feature/hide-emoji-button \
  origin/feature/dracula-theme origin/feature/bottom-nav
git push --force-with-lease origin dev
```

## Builds

The *Vextera builds* workflow publishes the rolling `dev-latest` prerelease:

- `vextera-arm64.apk`, signed with the `DEV_KEYSTORE_BASE64` /
  `DEV_KEYSTORE_PASSWORD` secrets (alias `dev`)
- `vextera-<date>.<run>-1-x86_64.pkg.tar.zst`, built from source in an
  Arch Linux container: `sudo pacman -U vextera-*.pkg.tar.zst`

The branding is applied at build time by `scripts/vextera/rebrand.sh`, so the
sources stay identical to upstream. Run it before building locally.

## Secrets

- `DEV_KEYSTORE_BASE64`, `DEV_KEYSTORE_PASSWORD`: APK signing
- `SYNC_TOKEN` (optional): fine-grained token with *Contents* and *Workflows*
  write access, needed when upstream changes workflow files
