#!/usr/bin/env bash
# One-time Firebase setup for Surgam Capital, run on your own Mac or PC.
#
#   1. Signs you in to Firebase (opens your browser).
#   2. Registers the Android, iOS and web apps in your Firebase project (skips ones that exist).
#   3. Adds the Android signing key fingerprints (from surgam-release.jks, if it is here).
#   4. Saves the combined settings as the FIREBASE_CONFIG_JSON secret in the mobile and web repos.
#   5. Starts a new APK/IPA build and redeploys the website.
#
# Usage:  bash scripts/firebase-setup.sh [firebase-project-id]
# Needs:  Node.js (for the Firebase CLI) and the GitHub CLI `gh`, signed in.
# It also turns on Email/Password and Google sign-in (firebase deploy --only auth), which creates
# the OAuth client IDs Google sign-in needs. Set SUPPORT_EMAIL to skip that question.
set -euo pipefail

ANDROID_PACKAGE="com.surgamcapital.surgam_capital"
IOS_BUNDLE="com.surgamcapital.surgamCapital"
MOBILE_REPO="surgam2801/surgamcapital-mobile"
WEB_REPO="surgam2801/surgamcapital-web"
FB="npx -y firebase-tools@latest"

# Node may be installed somewhere Terminal doesn't look by default.
for d in "$HOME/development/node/bin" /opt/homebrew/bin /usr/local/bin; do
  [ -x "$d/node" ] && case ":$PATH:" in *":$d:"*) ;; *) PATH="$d:$PATH" ;; esac
done
export PATH
command -v node >/dev/null || { echo "Node.js not found. On a Mac run: brew install node   (or get it from https://nodejs.org), then re-run."; exit 1; }
command -v gh >/dev/null || { echo "Install the GitHub CLI first (brew install gh), then: gh auth login"; exit 1; }

echo "== Signing in to Firebase (a browser window opens if needed)"
$FB login

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Runs a Firebase CLI command with --json into file $1; on failure prints the CLI's own error and stops.
fbjson() {
  local out="$1"; shift
  if ! $FB "$@" --json > "$out" 2> "$tmp/err.txt"; then :; fi
  node -e '
    const fs = require("fs");
    let r; try { r = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); } catch { r = null; }
    if (!r || r.status !== "success") {
      console.error("\nFirebase CLI error in: firebase " + process.argv.slice(3).join(" "));
      console.error((r && (r.error || JSON.stringify(r))) || fs.readFileSync(process.argv[2], "utf8") || "no output");
      process.exit(1);
    }
  ' "$out" "$tmp/err.txt" "$@" || exit 1
}

# The project ID (not its display name): from the argument, the only project, or a choice.
PROJECT="${1:-}"
if [ -z "$PROJECT" ]; then
  fbjson "$tmp/projects.json" projects:list
  node -e '
    const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).result || [];
    r.forEach((p) => console.log(`  ${p.projectId}  (${p.displayName})`));
  ' "$tmp/projects.json"
  PROJECT="$(node -e '
    const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).result || [];
    if (r.length === 1) process.stdout.write(r[0].projectId);
  ' "$tmp/projects.json")"
  if [ -n "$PROJECT" ]; then
    echo "Using project ID: $PROJECT"
  else
    printf "Firebase project ID to use (left column above): "
    read -r PROJECT
  fi
fi

# Prints the app ID of the existing app whose JSON mentions $2 on platform $1, or nothing.
find_app() {
  fbjson "$tmp/list.json" apps:list "$1" --project "$PROJECT"
  node -e '
    const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).result || [];
    const hit = r.find((a) => JSON.stringify(a).includes(process.argv[2]));
    if (hit) process.stdout.write(hit.appId);
  ' "$tmp/list.json" "$2"
}

create_app() { # platform, display name, extra flags...
  local platform="$1" name="$2"; shift 2
  fbjson "$tmp/create.json" apps:create "$platform" "$name" "$@" --project "$PROJECT"
  node -e 'process.stdout.write(JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).result.appId)' "$tmp/create.json"
}

echo "== Turning on Email/Password and Google sign-in in $PROJECT"
SUPPORT_EMAIL="${SUPPORT_EMAIL:-}"
if [ -z "$SUPPORT_EMAIL" ]; then
  printf "Support email shown on the Google sign-in screen (your Google account email): "
  read -r SUPPORT_EMAIL
fi
mkdir -p "$tmp/auth"
cat > "$tmp/auth/firebase.json" <<JSON
{
  "auth": {
    "providers": {
      "emailPassword": true,
      "googleSignIn": {
        "oAuthBrandDisplayName": "Surgam Capital",
        "supportEmail": "$SUPPORT_EMAIL",
        "authorizedRedirectUris": [
          "https://$PROJECT.firebaseapp.com/__/auth/handler",
          "http://localhost"
        ]
      }
    }
  }
}
JSON
# Deploying the auth config also creates the OAuth clients Google sign-in needs on each platform.
(cd "$tmp/auth" && $FB deploy --only auth --project "$PROJECT" --non-interactive) || {
  echo "Could not turn on sign-in from the CLI. Turn on Email/Password and Google in the console:"
  echo "  https://console.firebase.google.com/project/$PROJECT/authentication/providers"
  echo "then re-run this script."; exit 1; }

echo "== Registering apps in $PROJECT"
ANDROID_ID="$(find_app ANDROID "$ANDROID_PACKAGE")"
[ -n "$ANDROID_ID" ] || ANDROID_ID="$(create_app ANDROID "Surgam Capital Android" --package-name "$ANDROID_PACKAGE")"
IOS_ID="$(find_app IOS "$IOS_BUNDLE")"
[ -n "$IOS_ID" ] || IOS_ID="$(create_app IOS "Surgam Capital iOS" --bundle-id "$IOS_BUNDLE")"
WEB_ID="$(find_app WEB "Surgam Capital Web")"
[ -n "$WEB_ID" ] || WEB_ID="$(create_app WEB "Surgam Capital Web")"
echo "Android $ANDROID_ID | iOS $IOS_ID | Web $WEB_ID"

if [ -f surgam-release.jks ]; then
  echo "== Adding the release key fingerprints for Google sign-in on Android (enter the keystore password)"
  KT="keytool"
  [ -x "/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool" ] && KT="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"
  "$KT" -list -v -keystore surgam-release.jks -alias surgam > "$tmp/sha.txt"
  for kind in SHA1 SHA256; do
    sha="$(grep -E "^[[:space:]]*$kind:" "$tmp/sha.txt" | head -1 | awk '{print $2}')"
    [ -n "$sha" ] && { $FB apps:android:sha:create "$ANDROID_ID" "$sha" --project "$PROJECT" >/dev/null 2>&1 && echo "added $kind" || echo "$kind already added"; }
  done
else
  echo "(No surgam-release.jks here: skipping fingerprints. Google sign-in on Android needs them.)"
fi

echo "== Reading app settings"
fbjson "$tmp/android.json" apps:sdkconfig ANDROID "$ANDROID_ID" --project "$PROJECT"
fbjson "$tmp/ios.json" apps:sdkconfig IOS "$IOS_ID" --project "$PROJECT"
fbjson "$tmp/web.json" apps:sdkconfig WEB "$WEB_ID" --project "$PROJECT"

node - "$tmp" > "$tmp/config.json" <<'JS'
const fs = require("fs");
const dir = process.argv[2];
const read = (f) => JSON.parse(fs.readFileSync(`${dir}/${f}`, "utf8")).result;

const android = JSON.parse(read("android.json").fileContents);
const client = android.client[0];
const webClient = (client.oauth_client || []).find((c) => c.client_type === 3);

const plist = read("ios.json").fileContents;
const key = (k) => (plist.match(new RegExp(`<key>${k}</key>\\s*<string>([^<]*)</string>`)) || [])[1] || "";

const w = read("web.json");
const web = w.sdkConfig || JSON.parse(w.fileContents.match(/\{[\s\S]*\}/)[0].replace(/(\w+):/g, '"$1":'));

const cfg = {
  FIREBASE_PROJECT_ID: android.project_info.project_id,
  FIREBASE_MESSAGING_SENDER_ID: android.project_info.project_number,
  FIREBASE_STORAGE_BUCKET: android.project_info.storage_bucket || web.storageBucket || "",
  FIREBASE_AUTH_DOMAIN: web.authDomain || "",
  FIREBASE_ANDROID_API_KEY: client.api_key[0].current_key,
  FIREBASE_ANDROID_APP_ID: client.client_info.mobilesdk_app_id,
  FIREBASE_IOS_API_KEY: key("API_KEY"),
  FIREBASE_IOS_APP_ID: key("GOOGLE_APP_ID"),
  FIREBASE_IOS_BUNDLE_ID: key("BUNDLE_ID"),
  FIREBASE_IOS_CLIENT_ID: key("CLIENT_ID"),
  GOOGLE_WEB_CLIENT_ID: webClient ? webClient.client_id : "",
  FIREBASE_WEB_API_KEY: web.apiKey,
  FIREBASE_WEB_APP_ID: web.appId,
  FIREBASE_MEASUREMENT_ID: web.measurementId || "",
};
for (const k of Object.keys(cfg)) if (!cfg[k]) delete cfg[k];
process.stdout.write(JSON.stringify(cfg));
JS

node -e '
  const c = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
  console.log("Settings found:", Object.keys(c).join(", "));
  if (!c.GOOGLE_WEB_CLIENT_ID || !c.FIREBASE_IOS_CLIENT_ID)
    console.log("Note: no Google sign-in client IDs yet. Turn on Google in Authentication > Sign-in method, then re-run.");
' "$tmp/config.json"

echo "== Saving FIREBASE_CONFIG_JSON to GitHub"
gh secret set FIREBASE_CONFIG_JSON -R "$MOBILE_REPO" < "$tmp/config.json"
gh secret set FIREBASE_CONFIG_JSON -R "$WEB_REPO" < "$tmp/config.json"

echo "== Starting a new APK/IPA build and website deploy"
gh workflow run mobile-builds.yml -R "$MOBILE_REPO" --ref main
gh workflow run deploy-pages.yml -R "$WEB_REPO" --ref main
echo "Done. Builds: https://github.com/$MOBILE_REPO/actions  Web: https://github.com/$WEB_REPO/actions"
