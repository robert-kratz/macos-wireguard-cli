#!/bin/bash
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export XDG_CONFIG_HOME="$tmp/config with spaces"
"$repo/install.sh" "$tmp/bin"
cli="$tmp/bin/wireguard"
profiles="$XDG_CONFIG_HOME/wireguard-cli"

reject() {
    if "$cli" "$@" > "$tmp/rejected" 2>&1; then
        printf 'Command unexpectedly succeeded: %s\n' "$*" >&2
        exit 1
    fi
}

# These placeholders check import syntax and are never passed to WireGuard.
key=AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
printf '%s\r\n' '[Interface]' "PrivateKey = $key" 'Address = 192.168.10.200/24, fd20::200/64' \
    'DNS = 192.168.10.1, fritz.box' 'Table = off' '[Peer]' "PublicKey = $key" \
    'Endpoint = example.invalid:51820' 'AllowedIPs = 0.0.0.0/0, ::/0' \
    'PersistentKeepalive = 25 # keep' > "$tmp/export.conf"

"$cli" import home "$tmp/export.conf" --routes 192.168.10.0/24 fd00:10::/64
[[ $("$cli" home routes) == '192.168.10.0/24, fd00:10::/64' ]]
[[ $(stat -f %Lp "$profiles") == 700 ]]
[[ $(stat -f %Lp "$profiles/home.conf") == 600 ]]
if grep -Eq '^(DNS|Table) =' "$profiles/home.conf"; then
    printf '%s\n' 'The split-tunnel profile still contains DNS or Table settings.' >&2
    exit 1
fi
grep -qF 'PersistentKeepalive = 25' "$profiles/home.conf"
grep -qF 'Address = 192.168.10.200/32, fd20::200/128' "$profiles/home.conf"
reject import home "$tmp/export.conf"
reject import ../escape "$tmp/export.conf"
reject home routes 192.168.10.12/24
reject home routes ::/0
reject home routes 192.168.10.0/40
[[ $("$cli" home routes) == '192.168.10.0/24, fd00:10::/64' ]]

"$cli" import work "$tmp/export.conf"
[[ $("$cli" work routes) == '0.0.0.0/0, ::/0' ]]
[[ $("$cli" --complete 1 '') == $'import\nlist\nrename\ndelete\n--help\n--completion\nhome\nwork' ]]
[[ $("$cli" --complete 2 home) == $'on\noff\nstatus\nroutes' ]]
[[ $("$cli" --complete 2 rename) == $'home\nwork' ]]
[[ $("$cli" --complete 2 delete) == $'home\nwork' ]]
[[ $("$cli" --complete 2 import) == '' ]]
[[ $("$cli" --complete 3 import) == ':files' ]]
[[ $("$cli" --complete 4 import) == '--routes' ]]
[[ $("$cli" --complete 5 import) == '' ]]
[[ $(XDG_CONFIG_HOME="$tmp/absent" "$cli" --complete 1 '') == $'import\nlist\nrename\ndelete\n--help\n--completion' ]]
[[ ! -e $tmp/absent ]]
PATH="$tmp/bin:$PATH" /bin/bash -ec '
    eval "$(wireguard --completion bash)"
    COMP_WORDS=(wireguard home st)
    COMP_CWORD=2
    _wireguard_complete
    [[ "${COMPREPLY[0]}" == "status " ]]
'
PATH="$tmp/bin:$PATH" ZDOTDIR="$tmp" /bin/zsh -fec '
    source <(wireguard --completion zsh)
    [[ $_comps[wireguard] == _wireguard_complete ]]
'
grep -qF 'Address = 192.168.10.200/24, fd20::200/64' "$profiles/work.conf"
"$cli" work routes 10.2.0.0/16
[[ $("$cli" work routes) == '10.2.0.0/16' ]]
"$cli" rename work office
reject work status
reject rename office home
[[ $("$cli" list) == $'home\toff\noffice\toff' ]]
[[ $("$cli" office off) == 'office: off' ]]
"$cli" delete office
reject office status

sed '/^Table/i\
PostUp = false
' "$tmp/export.conf" > "$tmp/hook.conf"
reject import hook "$tmp/hook.conf"
[[ ! -e $profiles/hook.conf ]]
cp "$tmp/export.conf" "$tmp/multi.conf"
printf '[Peer]\nPublicKey = %s\nAllowedIPs = 10.0.0.0/8\n' "$key" >> "$tmp/multi.conf"
"$cli" import multi "$tmp/multi.conf"
reject multi routes 10.2.0.0/16
[[ $("$cli" multi routes) == $'0.0.0.0/0, ::/0\n10.0.0.0/8' ]]

"$cli" import race "$tmp/export.conf" > "$tmp/race-one" 2>&1 &
first=$!
"$cli" import race "$tmp/export.conf" > "$tmp/race-two" 2>&1 &
second=$!
successes=0
if wait "$first"; then successes=$((successes + 1)); fi
if wait "$second"; then successes=$((successes + 1)); fi
[[ $successes -eq 1 ]]

printf '%s\n' 'Profile management and split tunneling passed.'
