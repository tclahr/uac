#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# shellcheck disable=SC2006

# Count days since a specific date until now (today).
# Arguments:
#   string date: date in YYYY-MM-DD format
#   integer epoch_date: previously parsed timestamp (optional)
# Returns:
#   integer: number of days
_get_days_since_date_until_now()
{
  __gd_date="${1:-}"

  [ -n "${__gd_date}" ] || return 1
  __gd_epoch_now=`_get_epoch_date` || return 1
  __gd_epoch_date="${2:-}"
  if [ -z "${__gd_epoch_date}" ]; then
    __gd_epoch_date=`_get_epoch_date "${__gd_date}"` || return 1
  fi

  if [ "${__gd_epoch_date}" -gt "${__gd_epoch_now}" ]; then
    _error_msg "Date '${__gd_date}' cannot be greater than today."
    return 1
  fi

  # Zero is a valid result for today. expr returns a failure status for zero.
  awk -v now="${__gd_epoch_now}" -v start="${__gd_epoch_date}" 'BEGIN { print int((now - start) / 86400) }'
}
