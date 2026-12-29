#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# shellcheck disable=SC2006

# Get Unix Epoch timestamp for the current or given date.
# Arguments:
#   string date: date in YYYY-MM-DD format (optional)
# Returns:
#   string: epoch timestamp
_get_epoch_date()
{
  __ge_date="${1:-}"
  
  # get epoch timestamp for the given date
  if [ -n "${__ge_date}" ]; then
    case "${__ge_date}" in
      [1-9][0-9][0-9][0-9]-[01][0-9]-[0-3][0-9]) ;;
      *) return 1 ;;
    esac

    # Try GNU date, BSD date, older BusyBox date (MMDDhhmmYYYY) and Perl.
    __ge_format="+%s %Y-%m-%d"
    __ge_string=`echo "${__ge_date}" \
      | awk 'BEGIN { FS="-"; } { print $2$3"0000"$1; }' 2>/dev/null`
    __ge_result=`date -d "${__ge_date} 00:00:00" "${__ge_format}" 2>/dev/null \
      || date -j -f "%Y-%m-%d %H:%M:%S" "${__ge_date} 00:00:00" "${__ge_format}" 2>/dev/null \
      || date -d "${__ge_string}" "${__ge_format}" 2>/dev/null \
      || date_to_epoch.pl "${__ge_date}" 2>/dev/null` || return 1

    # Some date implementations silently roll invalid dates into the next month.
    # date_to_epoch.pl checks the local date itself and prints only the timestamp.
    printf "%s\n" "${__ge_result}" | awk -v expected="${__ge_date}" '
      $1 !~ /^-?[0-9]+$/ || (NF > 1 && $2 != expected) { exit 1 }
      { print $1 }'
  elif perl -e 'print time' >/dev/null 2>/dev/null; then
    # get current epoch timestamp
    perl -e 'print time' 2>/dev/null
  else
    # get current epoch timestamp
    date "+%s" 2>/dev/null
  fi
}
