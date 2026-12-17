#!/bin/sh
# Prepares this Docker host for the bots' sandbox (docs/bot-box.md): installs the seccomp profile and loads the AppArmor
# profile that compose.box.yaml starts the server under, the two the Kong Bot connector installs. deploy/install.sh runs
# it as root with KONG_BOT_PROFILES_DIR naming the folder that holds both; running it again changes nothing.
set -eu

PROFILES_DIR="${KONG_BOT_PROFILES_DIR:-}"
ETC_DIR="${KONG_BOT_ETC_DIR:-/etc/kong-bot}"
APPARMOR_DIR="${KONG_BOT_APPARMOR_DIR:-/etc/apparmor.d}"
LOADED="${KONG_BOT_APPARMOR_PROFILES:-/sys/kernel/security/apparmor/profiles}"
PROFILE=kongbot-home-narrow
SECCOMP=seccomp-kongbot-home.json

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

[ -n "$PROFILES_DIR" ] || fail "KONG_BOT_PROFILES_DIR must name the folder that holds the sandbox's profiles."
for file in "$PROFILES_DIR/$SECCOMP" "$PROFILES_DIR/$PROFILE.apparmor"; do
  [ -s "$file" ] || fail "The sandbox's profile $file is missing or empty."
done
command -v apparmor_parser >/dev/null 2>&1 ||
  fail "AppArmor's tools are missing. Run: sudo apt-get install -y apparmor  and then run this again."
security=$(docker info --format '{{json .SecurityOptions}}' 2>/dev/null || true)
case "$security" in
  *name=apparmor*) ;;
  *) fail "Docker on this server does not confine containers with AppArmor, which the sandbox needs. Restart Docker (sudo systemctl restart docker) and run this again." ;;
esac
case "$security" in
  *name=seccomp*) ;;
  *) fail "Docker on this server was built without seccomp, which the sandbox needs. Install Docker with: curl -fsSL https://get.docker.com | sudo sh  and run this again." ;;
esac
# Written as root: a link left in place of a profile would point the write somewhere else.
for target in "$ETC_DIR" "$ETC_DIR/$SECCOMP" "$APPARMOR_DIR/$PROFILE"; do
  [ ! -L "$target" ] || fail "$target is a symbolic link. Remove it and run this again."
done

install -d -m 0755 "$ETC_DIR"
install -m 0644 "$PROFILES_DIR/$SECCOMP" "$ETC_DIR/$SECCOMP"
install -m 0644 "$PROFILES_DIR/$PROFILE.apparmor" "$APPARMOR_DIR/$PROFILE"
apparmor_parser -r -W "$APPARMOR_DIR/$PROFILE" ||
  fail "AppArmor refused the sandbox's profile (its message is above). Run this again; if it still fails, send us that message."
if [ -r "$LOADED" ] && ! grep -q "^$PROFILE " "$LOADED"; then
  fail "AppArmor did not load the sandbox's profile. Restart the server and run this again."
fi
