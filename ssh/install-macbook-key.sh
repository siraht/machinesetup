#!/bin/sh
# Run as the intended login user from a trusted checkout of this repository.
# The SSH server must accept ssh-mldsa44-ed25519 and read authorized_keys2.
set -eu
umask 077
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
key=$(cat "$here/macbook.pub")
case "$key" in ssh-mldsa44-ed25519\ *) ;; *) exit 1 ;; esac
dir=${HOME:?}/.ssh
mkdir -p "$dir"
file=$dir/authorized_keys2
if [ -L "$file" ]; then echo "Refusing to edit a symlink: $file" >&2; exit 1; fi
touch "$file"
(
  flock -x 9
  grep -Fqx -- "$key" "$file" || printf '\n%s\n' "$key" >&9
) 9>>"$file"
