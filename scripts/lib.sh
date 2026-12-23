# Shared guards for the build/switch scripts. Source this file; do not execute.

# Nix flakes only see tracked files. A new module that was never `git add`ed
# either fails with a confusing missing-path error or silently stays out of the
# evaluation. Refuse before invoking Nix.
check_untracked_nix() {
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    return 0
  fi

  local untracked
  untracked="$(git ls-files --others --exclude-standard -- '*.nix')"
  if [ -n "$untracked" ]; then
    printf 'ERROR: untracked .nix files (Nix flakes ignore them; git add them first):\n' >&2
    printf '%s\n' "$untracked" >&2
    return 1
  fi
}

# A generation built from another host's configuration points / and /boot at
# disks that do not exist here, so the next boot fails. Check the configured
# boot devices against the running machine before building.
check_boot_devices() {
  local host="${1:?usage: check_boot_devices <host>}"
  local devices device
  devices="$(nix eval --raw ".#nixosConfigurations.${host}.config.fileSystems" --apply \
    'fs: builtins.concatStringsSep "\n" (builtins.filter (d: builtins.substring 0 5 d == "/dev/") (map (m: toString ((builtins.getAttr m fs).device or "")) (builtins.filter (m: builtins.hasAttr m fs) [ "/" "/nix" "/boot" ])))')"

  while IFS= read -r device; do
    if [ -n "$device" ] && [ ! -e "$device" ]; then
      printf 'ERROR: %s boots from %s, which does not exist on this machine.\n' "$host" "$device" >&2
      printf 'Refusing to switch: the new generation would not be able to boot.\n' >&2
      return 1
    fi
  done <<<"$devices"
}
