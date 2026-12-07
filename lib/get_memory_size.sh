#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# shellcheck disable=SC2003,SC2006

# Get the system's architecture.
# Arguments:
#   string operating_system: operating system name
# Returns:
#   integer: memory size in mebibytes (MiB)
_get_memory_size()
{
  __gms_operating_system="${1:-}"

  case "${__gms_operating_system}" in
    "aix")
      prtconf | awk '/^Memory Size:/ {print $3}'
      ;;
    "esxi")
      esxcli hardware memory get | awk '/Physical Memory:/ {print int($3 / 1024 / 1024)}'
      ;;
    "freebsd"|"netbsd"|"netscaler"|"openbsd")
      __gms_memory_size=`sysctl -n hw.physmem` # in bytes
      expr "${__gms_memory_size}" / 1024 / 1024
      ;;
    "macos")
      # hw.physmem is the legacy 32-bit HW_PHYSMEM OID and reports incorrect
      # values on systems with more than 2 GiB of RAM. Use hw.memsize instead.
      __gms_memory_size=`sysctl -n hw.memsize 2>/dev/null`
      if [ -z "${__gms_memory_size}" ]; then # very old macOS releases
        __gms_memory_size=`sysctl -n hw.physmem`
      fi
      expr "${__gms_memory_size}" / 1024 / 1024
      ;;
    "linux")
      awk '/^MemTotal:/ {print int($2 / 1024)}' /proc/meminfo
      ;;
    "solaris")
      prtconf | awk '/^Memory size:/ {print $3}'
      ;;
  esac
}
