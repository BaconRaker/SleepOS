# shellcheck shell=bash
# SleepOS — slur_mode shell integration.
# Enabled with SLUR_MODE=1 in /etc/hygiene.conf (or export SLUR_MODE=1).

# only read SLUR_MODE (don't source the whole conf into every shell)
if [ -r /etc/hygiene.conf ]; then
  _slur=$(sed -n 's/^SLUR_MODE=\([01]\).*/\1/p' /etc/hygiene.conf | tail -n1)
  [ -n "$_slur" ] && SLUR_MODE="$_slur"
  unset _slur
fi
: "${SLUR_MODE:=0}"

# Unknown command: honest instead of the default bash message.
command_not_found_handle() {
  if [ "$SLUR_MODE" = "1" ] && [ -x /usr/local/bin/slur ]; then
    /usr/local/bin/slur "command not found: $1"
  else
    printf 'bash: %s: command not found\n' "$1" >&2
  fi
  return 127
}

# rm -rf guard: refuses the classic catastrophe, and says why.
rm() {
  local recursive=0 force=0 arg
  for arg in "$@"; do
    case "$arg" in
      -*) case "$arg" in *r*|*R*) recursive=1 ;; esac
          case "$arg" in *f*) force=1 ;; esac ;;
    esac
  done

  if [ "$recursive" = 1 ] && [ "$force" = 1 ]; then
    for arg in "$@"; do
      # shellcheck disable=SC2088  # the literal "~" is the point
      case "$arg" in
        -*) continue ;;
        /|'~'|'~/')
          if [ "$SLUR_MODE" = "1" ] && [ -x /usr/local/bin/slur ]; then
            /usr/local/bin/slur "no no. baby mode. sudo privileges: none."
          else
            printf 'sleepos: refusing to rm -rf %s\n' "$arg" >&2
          fi
          return 1
          ;;
        /*|~/*)
          # a top-level directory, e.g. /home or ~/Documents but not /tmp/foo
          if [ "$(dirname "$arg")" = "/" ] || [ "$(dirname "$arg")" = '~' ]; then
            if [ "$SLUR_MODE" = "1" ] && [ -x /usr/local/bin/slur ]; then
              /usr/local/bin/slur "think about what you are about to delete: $arg"
            else
              printf 'sleepos: refusing to rm -rf %s\n' "$arg" >&2
            fi
            return 1
          fi
          ;;
      esac
    done
  fi

  command rm "$@"
}
