#!/bin/bash
# Print diagnostics useful for debugging a failed test run.
# Usage: tests/diagnostics.sh [path/to/weston.log]

under_log_group=0

# begin_section closes the previous group, but a call to
# end_section is needed after the last begin_section.
end_section() {
  if [ "$under_log_group" = 1 ]; then
    echo "::endgroup::"
    under_log_group=0
  fi
}

begin_section() {
  end_section
  if [ -n "${GITHUB_ACTIONS:-}" ]; then
    echo "::group::$*"
    under_log_group=1
  else
    echo; echo "== $*"
  fi
}


begin_section "snap list"
snap list

begin_section "snap connections"
snap connections gaming-graphics-tester

begin_section "snap changes"
snap changes

if [ -n "${1:-}" ]; then
  begin_section "weston log"
  cat "$1"
fi

begin_section "AppArmor/seccomp denials"
sudo dmesg | grep -Ei 'apparmor="DENIED"|seccomp' | tail -n 200

begin_section "snapd journal"
sudo journalctl -u snapd --no-pager -n 200

begin_section "environment"
echo "XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
echo "WAYLAND_DISPLAY=$WAYLAND_DISPLAY"
echo "DISPLAY=$DISPLAY"

end_section

exit 0
