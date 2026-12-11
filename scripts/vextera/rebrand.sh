#!/usr/bin/env bash
# Applies the vextera fork branding to a checkout before building, so the
# sources stay identical to upstream and merges stay conflict free.
# Vextera installs next to Extera: own app id, data folder and keyring entry.
set -euo pipefail

cd "$(dirname "$0")/../.."

APP_ID="de.devfin.vextera"
APP_NAME="Vextera"
BINARY_NAME="vextera"

replace() {
  local file="$1" from="$2" to="$3"
  local contents
  contents=$(<"$file")
  if [[ "$contents" != *"$from"* ]]; then
    [[ "$contents" == *"$to"* ]] && return 0
    echo "rebrand: '$from' not found in $file (upstream changed?)" >&2
    exit 1
  fi
  FROM="$from" TO="$to" perl -0pi -e 's/\Q$ENV{FROM}\E/$ENV{TO}/g' "$file"
}

replace android/app/build.gradle.kts \
  'applicationId = "xyz.extera.next"' "applicationId = \"$APP_ID\""
replace android/app/src/main/AndroidManifest.xml \
  'android:label="Extera Next"' "android:label=\"$APP_NAME\""

replace linux/CMakeLists.txt \
  'set(BINARY_NAME "extera_next")' "set(BINARY_NAME \"$BINARY_NAME\")"
replace linux/CMakeLists.txt \
  'set(APPLICATION_ID "xyz.extera.next")' "set(APPLICATION_ID \"$APP_ID\")"
replace linux/my_application.cc '"Extera Next"' "\"$APP_NAME\""

REPO_URL="https://github.com/Velcorn/Vextera"
cfg=lib/config/app_config.dart
replace "$cfg" "_applicationName = 'Extera'" "_applicationName = '$APP_NAME'"
replace "$cfg" \
  "'https://source.extera.xyz/api/v1/repos/Extera/Extera/releases'" \
  "'https://api.github.com/repos/Velcorn/Vextera/releases'"
replace "$cfg" "downloadUpdateUrl = 'https://extera.xyz/'" \
  "downloadUpdateUrl = '$REPO_URL/releases/latest'"
replace "$cfg" "'https://source.extera.xyz/Extera/Extera/src/branch/main/PRIVACY.md'" \
  "'$REPO_URL/blob/dev/VEXTERA_PRIVACY.md'"
replace lib/config/app_settings.dart \
  "'https://source.extera.xyz/Extera/Extera/blob/main/PRIVACY.md'" \
  "'$REPO_URL/blob/dev/VEXTERA_PRIVACY.md'"
replace "$cfg" "sourceCodeUrl = 'https://source.extera.xyz/Extera/Extera'" \
  "sourceCodeUrl = '$REPO_URL'"
replace "$cfg" "'https://source.extera.xyz/Extera/Extera/issues'" "'$REPO_URL/issues'"
replace "$cfg" "'https://source.extera.xyz/Extera/Extera/src/branch/main/CHANGELOG.md'" \
  "'$REPO_URL/releases'"
replace "$cfg" "host: 'source.extera.xyz'" "host: 'github.com'"
replace "$cfg" "path: '/Extera/Extera/issues'" "path: '/Velcorn/Vextera/issues'"
replace lib/config/app_settings.dart \
  "applicationName<String>('xyz.extera.app_name', 'Extera')" \
  "applicationName<String>('xyz.extera.app_name', '$APP_NAME')"
replace lib/config/app_settings.dart \
  "'https://extera.xyz/logo.svg'" \
  "'$REPO_URL/raw/refs/heads/dev/branding/linux/de.devfin.vextera.png'"
replace lib/config/app_settings.dart \
  "website<String>('xyz.extera.website', 'https://extera.xyz')" \
  "website<String>('xyz.extera.website', '$REPO_URL')"
replace lib/config/app_settings.dart \
  "'https://source.extera.xyz/Extera/Extera/blob/main/README.md'" \
  "'$REPO_URL/blob/dev/README.md'"
replace lib/pages/bootstrap/view_model/bootstrap_view_model.dart \
  "fileName: 'Extera-Recovery-Key-" "fileName: '$APP_NAME-Recovery-Key-"
# app name in all translations; invites still point to upstream Extera
perl -pi -e 's/\bExtera\b/Vextera/g unless /"inviteText"/' assets/l10n/*.arb

cp branding/logo.png assets/logo.png
cp branding/logo.png assets/info-logo.png
cp branding/logo_transparent.png assets/logo_transparent.png
cp branding/banner_transparent.png assets/banner_transparent.png

cp branding/logo.png web/favicon.png
cp branding/logo.png web/icons/Icon-512.png
cp branding/logo-192.png web/icons/Icon-192.png
replace web/index.html 'content="Extera"' "content=\"$APP_NAME\""
replace web/index.html '<title>Extera</title>' "<title>$APP_NAME</title>"
replace web/manifest.json '"Extera"' "\"$APP_NAME\""
replace web/index.html '  <picture id="splash">
    <source
      srcset="splash/img/light-1x.png 1x, splash/img/light-2x.png 2x, splash/img/light-3x.png 3x, splash/img/light-4x.png 4x"
      media="(prefers-color-scheme: light) or (prefers-color-scheme: no-preference)">
    <source
      srcset="splash/img/dark-1x.png 1x, splash/img/dark-2x.png 2x, splash/img/dark-3x.png 3x, splash/img/dark-4x.png 4x"
      media="(prefers-color-scheme: dark)">
    <img class="center" src="splash/img/light-1x.png" />
  </picture>' '  <picture id="splash">
    <img class="center" src="favicon.png" width="177" height="177" />
  </picture>'

res=android/app/src/main/res
cp branding/logo-192.png "$res/drawable-mdpi/vextera_splash.png"
for background in "$res"/drawable*/launch_background.xml; do
  replace "$background" '@drawable/splash"' '@drawable/vextera_splash"'
done
cp branding/android/drawable/ic_launcher_foreground.xml \
  branding/android/drawable/ic_launcher_monochrome.xml \
  branding/android/drawable/ic_launcher_minimal_foreground.xml "$res/drawable/"
for density in "$res"/mipmap-*dpi; do
  cp branding/android/ic_launcher.png "$density/ic_launcher.png"
done
cp branding/android/drawable/notifications_icon.xml "$res/drawable-anydpi-v24/"
for density in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  cp "branding/android/notifications_icon/$density.png" \
    "$res/drawable-$density/notifications_icon.png"
done
replace "$res/values/ic_launcher_background.xml" '#FFFFFF' '#282A36'

echo "rebrand: applied $APP_NAME ($APP_ID)"
