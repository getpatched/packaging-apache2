#!/usr/bin/env bash
set -euo pipefail

apache2ctl -t

work=$(mktemp -d)
server_pid=
cleanup() {
  if [[ -n "$server_pid" ]]; then
    # timeout forwards TERM to Apache and escalates if Apache does not exit.
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT

chmod 0755 "$work"
mkdir -m 0755 "$work/www"
printf '%s\n' 'GetPatched Apache package smoke test' > "$work/www/test.txt"
chmod 0644 "$work/www/test.txt"
cat > "$work/httpd.conf" <<CONFIG
ServerRoot "$work"
ServerName localhost
Listen 127.0.0.1:8080
LoadModule mpm_event_module /usr/lib/apache2/modules/mod_mpm_event.so
LoadModule authz_core_module /usr/lib/apache2/modules/mod_authz_core.so
User www-data
Group www-data
ErrorLog "$work/error.log"
PidFile "$work/httpd.pid"
DocumentRoot "$work/www"
<Directory "$work/www">
    Require all granted
</Directory>
CONFIG

timeout --kill-after=3s 30s /usr/sbin/apache2 -f "$work/httpd.conf" -DFOREGROUND &
server_pid=$!

if ! status=$(curl --noproxy '*' --silent --show-error --connect-timeout 1 \
    --max-time 2 --retry 5 --retry-connrefused --retry-max-time 10 \
    --output "$work/response" --write-out '%{http_code}' \
    http://127.0.0.1:8080/test.txt) ||
    [[ "$status" != 200 ]] ||
    ! cmp "$work/www/test.txt" "$work/response"; then
  if [[ -f "$work/error.log" ]]; then
    cat "$work/error.log" >&2
  fi
  exit 1
fi

echo 'Apache served the expected file over loopback HTTP.'
