#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# shellcheck disable=SC2006

# Build a working find command line based on the given parameters to search for files in a directory hierarchy.
# Arguments:
#   string path: path
#   string path_pattern: pipe-separated list of path patterns (optional)
#   string name_pattern: pipe-separated list of name patterns (optional)
#   string exclude_path_pattern: pipe-separated list of exclude path patterns (optional)
#   string exclude_name_pattern: pipe-separated list of exclude name patterns (optional)
#   integer max_depth: max depth (optional)
#   string file_type: file type (optional)
#   integer min_file_size: minimum file size (optional)
#   integer max_file_size: maximum file size (optional)
#   string permissions: permissions (optional)
#   boolean no_group: no group corresponds to file's numeric group ID (optional)
#   boolean no_user: No user corresponds to file's numeric user ID (optional)
#   string print0: uses -print0 instead of -print (optional)
#   integer start_date_days: elapsed days since the start date, including zero (optional)
#   integer end_date_days: elapsed days since the end date, including zero (optional)
#   boolean is_rescursive: add semicolon at the end of the find command (optional)
# Returns:
#   string: command line
_build_find_command()
{
  # some systems such as Solaris 10 do not support more than 9 parameters
  # on functions, not even using curly braces {} e.g. ${10}
  # so the solution was to use shift
  __bf_path="${1:-}"
  shift
  __bf_path_pattern="${1:-}"
  shift
  __bf_name_pattern="${1:-}"
  shift
  __bf_exclude_path_pattern="${1:-}"
  shift
  __bf_exclude_name_pattern="${1:-}"
  shift
  __bf_max_depth="${1:-0}"
  shift
  __bf_file_type="${1:-}"
  shift
  __bf_min_file_size="${1:-}"
  shift
  __bf_max_file_size="${1:-}"
  shift
  __bf_permissions="${1:-}"
  shift
  __bf_no_group="${1:-false}"
  shift
  __bf_no_user="${1:-false}"
  shift
  __bf_print0="${1:-false}"
  shift
  __bf_start_date_days="${1:-}"
  shift
  __bf_end_date_days="${1:-}"
  shift
  __bf_is_recursive="${1:-false}"

  if [ -z "${__bf_path}" ]; then
    _log_msg ERR "_build_find_command: empty path parameter"
    return 1
  fi

  # Build recursive parameters to be used with find.
  # Arguments:
  #   string parameter: parameter
  #   string items: pipe-separated value list of items
  #   boolean quote: add value between double-quotes
  # Returns:
  #   string: recursive parameter string
  _build_recursive_parameter()
  {
    __br_parameter="${1:-}"
    __br_items="${2:-}"
    __br_quote="${3:-false}"

    __br_quote_param=""
    ${__br_quote} && __br_quote_param="\""

    echo "${__br_items}" \
      | awk -v __br_param="${__br_parameter}" -v __br_quote_param="${__br_quote_param}" 'BEGIN { FS="|"; } {
          for(N = 1; N <= NF; N ++) {
            if ($N != "") {
              if (N == 1) {
                printf "%s %s%s%s", __br_param, __br_quote_param, $N, __br_quote_param;
              }
              else {
                printf " -o %s %s%s%s", __br_param, __br_quote_param, $N, __br_quote_param;
              }
            }
          }
        }'
  }

  __bf_perl_command_exists=false
  command_exists "perl" && __bf_perl_command_exists=true
  __bf_find_tool="find"
  __bf_find_params=""

  # global options such as -maxdepth must be specified before other arguments.
  # i.e., -maxdepth affects tests specified before it as well as those specified after it.
  # build -maxdepth parameter
  if [ "${__UAC_CONF_MAX_DEPTH}" -gt 0 ] && [ "${__bf_max_depth}" -eq 0 ]; then
    __bf_max_depth="${__UAC_CONF_MAX_DEPTH}"
  fi
  if [ "${__bf_max_depth}" -gt 0 ]; then
    if ${__UAC_TOOL_FIND_MAXDEPTH_SUPPORT}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-maxdepth ${__bf_max_depth}"
    elif ${__bf_perl_command_exists}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-maxdepth ${__bf_max_depth}"
      __bf_find_tool="find.pl"
    fi
  fi

  # build -path prune parameter
  if [ -n "${__bf_exclude_path_pattern}" ]; then
    if ${__UAC_TOOL_FIND_OPERATORS_SUPPORT} && ${__UAC_TOOL_FIND_PATH_SUPPORT} && ${__UAC_TOOL_FIND_PRUNE_SUPPORT}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-path\" \"${__bf_exclude_path_pattern}\" true` \) -prune -o"
    elif ${__bf_perl_command_exists}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-path\" \"${__bf_exclude_path_pattern}\" true` \) -prune -o"
      __bf_find_tool="find.pl"
    fi
  fi

  # build -path parameter
  # -path parameter will be added even if find does not support it
  if [ -n "${__bf_path_pattern}" ]; then
    if _is_psv "${__bf_path_pattern}"; then
      if ${__UAC_TOOL_FIND_OPERATORS_SUPPORT} && ${__UAC_TOOL_FIND_PATH_SUPPORT}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-path\" \"${__bf_path_pattern}\" true` \)"
      elif ${__bf_perl_command_exists}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-path\" \"${__bf_path_pattern}\" true` \)"
        __bf_find_tool="find.pl"
      else
        # shellcheck disable=SC2162,SC2030
        echo "${__bf_path_pattern}" \
          | awk 'BEGIN{RS="|"} {print $0}' \
          | while read __bf_path_pattern_line && [ -n "${__bf_path_pattern_line}" ]; do
              _build_find_command \
                "${__bf_path}" \
                "${__bf_path_pattern_line}" \
                "${__bf_name_pattern}" \
                "${__bf_exclude_path_pattern}" \
                "${__bf_exclude_name_pattern}" \
                "${__bf_max_depth}" \
                "${__bf_file_type}" \
                "${__bf_min_file_size}" \
                "${__bf_max_file_size}" \
                "${__bf_permissions}" \
                "${__bf_no_group}" \
                "${__bf_no_user}" \
                "${__bf_print0}" \
                "${__bf_start_date_days}" \
                "${__bf_end_date_days}" \
                true
            done
        return
      fi
    else
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-path \"${__bf_path_pattern}\""
      if ${__UAC_TOOL_FIND_PATH_SUPPORT}; then
        true
      elif ${__bf_perl_command_exists}; then
        __bf_find_tool="find.pl"
      fi
    fi
  fi

  # build -name prune parameter
  if [ -n "${__bf_exclude_name_pattern}" ]; then
    if ${__UAC_TOOL_FIND_OPERATORS_SUPPORT} && ${__UAC_TOOL_FIND_PRUNE_SUPPORT}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-name\" \"${__bf_exclude_name_pattern}\" true` \) -prune -o"
    elif ${__bf_perl_command_exists}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-name\" \"${__bf_exclude_name_pattern}\" true` \) -prune -o"
      __bf_find_tool="find.pl"
    fi
  fi

  # build -name parameter
  if [ -n "${__bf_name_pattern}" ]; then
    if _is_psv "${__bf_name_pattern}"; then
      if ${__UAC_TOOL_FIND_OPERATORS_SUPPORT}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-name\" \"${__bf_name_pattern}\" true` \)"
      elif ${__bf_perl_command_exists}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-name\" \"${__bf_name_pattern}\" true` \)"
        __bf_find_tool="find.pl"
      else
        # shellcheck disable=SC2162,SC2030
        echo "${__bf_name_pattern}" \
          | awk 'BEGIN{RS="|"} {print $0}' \
          | while read __bf_name_pattern_line && [ -n "${__bf_name_pattern_line}" ]; do
              _build_find_command \
                "${__bf_path}" \
                "${__bf_path_pattern}" \
                "${__bf_name_pattern_line}" \
                "${__bf_exclude_path_pattern}" \
                "${__bf_exclude_name_pattern}" \
                "${__bf_max_depth}" \
                "${__bf_file_type}" \
                "${__bf_min_file_size}" \
                "${__bf_max_file_size}" \
                "${__bf_permissions}" \
                "${__bf_no_group}" \
                "${__bf_no_user}" \
                "${__bf_print0}" \
                "${__bf_start_date_days}" \
                "${__bf_end_date_days}" \
                true
            done
        return
      fi
    else
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-name \"${__bf_name_pattern}\""
    fi
  fi

  # build -type parameter
  if [ -n "${__bf_file_type}" ]; then
    if _is_psv "${__bf_file_type}"; then
      if ${__UAC_TOOL_FIND_OPERATORS_SUPPORT} && ${__UAC_TOOL_FIND_TYPE_SUPPORT}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-type\" \"${__bf_file_type}\"` \)"
      elif ${__bf_perl_command_exists}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-type\" \"${__bf_file_type}\"` \)"
        __bf_find_tool="find.pl"
      elif ${__UAC_TOOL_FIND_TYPE_SUPPORT}; then
        # shellcheck disable=SC2162,SC2030
        echo "${__bf_file_type}" \
          | awk 'BEGIN{RS="|"} {print $0}' \
          | while read __bf_file_type_line && [ -n "${__bf_file_type_line}" ]; do
              _build_find_command \
                "${__bf_path}" \
                "${__bf_path_pattern}" \
                "${__bf_name_pattern}" \
                "${__bf_exclude_path_pattern}" \
                "${__bf_exclude_name_pattern}" \
                "${__bf_max_depth}" \
                "${__bf_file_type_line}" \
                "${__bf_min_file_size}" \
                "${__bf_max_file_size}" \
                "${__bf_permissions}" \
                "${__bf_no_group}" \
                "${__bf_no_user}" \
                "${__bf_print0}" \
                "${__bf_start_date_days}" \
                "${__bf_end_date_days}" \
                true
            done
        return
      fi
    elif ${__UAC_TOOL_FIND_TYPE_SUPPORT}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-type ${__bf_file_type}"
    elif ${__bf_perl_command_exists}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-type ${__bf_file_type}"
      __bf_find_tool="find.pl"
    fi
  fi

  # build -size parameter
  if [ -n "${__bf_min_file_size}" ]; then
    if ${__UAC_TOOL_FIND_SIZE_SUPPORT}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-size +${__bf_min_file_size}c"
    elif ${__bf_perl_command_exists}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-size +${__bf_min_file_size}c"
      __bf_find_tool="find.pl"
    fi
  fi
  if [ -n "${__bf_max_file_size}" ]; then
    if ${__UAC_TOOL_FIND_SIZE_SUPPORT}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-size -${__bf_max_file_size}c"
    elif ${__bf_perl_command_exists}; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-size -${__bf_max_file_size}c"
      __bf_find_tool="find.pl"
    fi
  fi

  # build -perm parameter
  # -perm parameter will be added even if find does not support it
  if [ -n "${__bf_permissions}" ]; then
    if _is_psv "${__bf_permissions}"; then
      if ${__UAC_TOOL_FIND_OPERATORS_SUPPORT}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-perm\" \"${__bf_permissions}\"` \)"
      elif ${__bf_perl_command_exists}; then
        __bf_find_params="${__bf_find_params}${__bf_find_params:+ }\( `_build_recursive_parameter \"-perm\" \"${__bf_permissions}\"` \)"
        __bf_find_tool="find.pl"
      else
        # shellcheck disable=SC2162,SC2030
        echo "${__bf_permissions}" \
          | awk 'BEGIN{RS="|"} {print $0}' \
          | while read __bf_permissions_line && [ -n "${__bf_permissions_line}" ]; do
              _build_find_command \
                "${__bf_path}" \
                "${__bf_path_pattern}" \
                "${__bf_name_pattern}" \
                "${__bf_exclude_path_pattern}" \
                "${__bf_exclude_name_pattern}" \
                "${__bf_max_depth}" \
                "${__bf_file_type}" \
                "${__bf_min_file_size}" \
                "${__bf_max_file_size}" \
                "${__bf_permissions_line}" \
                "${__bf_no_group}" \
                "${__bf_no_user}" \
                "${__bf_print0}" \
                "${__bf_start_date_days}" \
                "${__bf_end_date_days}" \
                true
            done
        return
      fi
    else
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-perm ${__bf_permissions}"
    fi
  fi

  # build -nogroup parameter
  # -nogroup parameter will be added even if find does not support it
  if ${__bf_no_group}; then
    __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-nogroup"
    if ${__UAC_TOOL_FIND_NOGROUP_SUPPORT}; then
      true
    elif ${__bf_perl_command_exists}; then
      __bf_find_tool="find.pl"
    fi
  fi

  # build -nouser parameter
  # -nouser parameter will be added even if find does not support it
  if ${__bf_no_user}; then
    __bf_find_params="${__bf_find_params}${__bf_find_params:+ }-nouser"
    if ${__UAC_TOOL_FIND_NOUSER_SUPPORT}; then
      true
    elif ${__bf_perl_command_exists}; then
      __bf_find_tool="find.pl"
    fi
  fi

  # Select the tool before choosing the date format.
  __bf_print_param="-print"
  if ${__bf_print0}; then
    if ${__UAC_TOOL_FIND_PRINT0_SUPPORT}; then
      __bf_print_param="-print0"
    elif ${__bf_perl_command_exists}; then
      __bf_print_param="-print0"
      __bf_find_tool="find.pl"
    fi
  fi

  # Empty bounds disable filtering. Zero days means today.
  if [ -n "${__bf_start_date_days}${__bf_end_date_days}" ]; then
    __bf_date_mode="${__UAC_FIND_DATE_MODE:-days}"
    if [ "${__bf_date_mode}" = "native" ] && [ "${__bf_find_tool}" = "find.pl" ]; then
      __bf_date_mode=perl
    fi
    case "${__bf_date_mode}" in
      native)
        __bf_start_time="${__UAC_FIND_START_TIME}"
        __bf_end_time="${__UAC_FIND_END_TIME}"
        ;;
      perl)
        __bf_find_tool="find.pl"
        # Perl lstat returns whole seconds.
        __bf_start_time="@${__UAC_FIND_START_SECOND}"
        __bf_end_time="@${__UAC_FIND_END_SECOND}"
        ;;
      days)
        [ "${__bf_start_date_days}" = "0" ] && __bf_start_date_days=1
        ;;
    esac

    # Both bounds must match the same timestamp. Any enabled timestamp may match.
    __bf_first_time=""
    __bf_other_times=""
    for __bf_field in m c a; do
      case "${__bf_field}" in
        m) ${__UAC_CONF_ENABLE_FIND_MTIME} || continue
           __bf_supported="${__UAC_TOOL_FIND_MTIME_SUPPORT}" ;;
        c) ${__UAC_CONF_ENABLE_FIND_CTIME} || continue
           __bf_supported="${__UAC_TOOL_FIND_CTIME_SUPPORT}" ;;
        a) ${__UAC_CONF_ENABLE_FIND_ATIME} || continue
           __bf_supported="${__UAC_TOOL_FIND_ATIME_SUPPORT}" ;;
      esac
      __bf_time=""
      if [ "${__bf_date_mode}" = "days" ]; then
        if [ "${__bf_supported}" = "false" ]; then
          ${__bf_perl_command_exists} || continue
          __bf_find_tool="find.pl"
        fi
        if [ -n "${__bf_start_date_days}" ]; then
          __bf_time="-${__bf_field}time -${__bf_start_date_days}"
        fi
        if [ -n "${__bf_end_date_days}" ]; then
          __bf_time="${__bf_time}${__bf_time:+ }-${__bf_field}time +${__bf_end_date_days}"
        fi
      else
        if [ -n "${__bf_start_date_days}" ]; then
          __bf_time="-newer${__bf_field}t \"${__bf_start_time}\""
        fi
        if [ -n "${__bf_end_date_days}" ]; then
          __bf_time="${__bf_time}${__bf_time:+ }! -newer${__bf_field}t \"${__bf_end_time}\""
        fi
      fi
      if [ -z "${__bf_first_time}" ]; then
        __bf_first_time="${__bf_time}"
      elif ${__UAC_TOOL_FIND_OPERATORS_SUPPORT} || ${__bf_perl_command_exists}; then
        ${__UAC_TOOL_FIND_OPERATORS_SUPPORT} || __bf_find_tool="find.pl"
        __bf_other_times="${__bf_other_times} -o \( ${__bf_time} \)"
      fi
    done
    if [ -n "${__bf_other_times}" ]; then
      __bf_first_time="\( \( ${__bf_first_time} \)${__bf_other_times} \)"
    fi
    if [ -n "${__bf_first_time}" ]; then
      __bf_find_params="${__bf_find_params}${__bf_find_params:+ }${__bf_first_time}"
    fi
  fi
  __bf_find_params="${__bf_find_params}${__bf_find_params:+ }${__bf_print_param}"

  if ${__bf_is_recursive}; then
    printf "%s %s %s; " "${__bf_find_tool}" "${__bf_path}" "${__bf_find_params}"
  else
    printf "%s %s %s" "${__bf_find_tool}" "${__bf_path}" "${__bf_find_params}"
  fi

}
