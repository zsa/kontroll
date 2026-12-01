# Alfred workflow script: turns "kb <command>" into Kontroll calls.
# Runs under /bin/zsh --no-rcs. Alfred passes the typed text as $1 and the
# workflow's configuration as environment variables:
#   kontroll_path  full path to kontroll (a leading ~ is allowed)
#   layer_names    optional, e.g. "base=0 nav=1 symbols=2"
#
# Commands (several can be joined with ";", which is how scenes work):
#   layer <number|name>    switch to a layer (layers count from 0)
#   color <hex|name>       set every key to one color
#   key <led> <hex|name>   set one key (LED numbers: writewithout.ink/tools/led-map/)
#   reset                  put the normal lighting back
#   brighter | dimmer      change the keyboard's brightness by one step

kontroll="${kontroll_path/#\~/$HOME}"
if [[ ! -x "$kontroll" ]]; then
  print -r -- "Can't find Kontroll at $kontroll. Set its path in the workflow's configuration."
  exit 0
fi

typeset -A colors=(
  red ff0000  orange ff6a00  yellow ffd000  green 00c853  teal 00b3a6
  blue 0050ff  purple 8a2be2  pink ff4fa3  white ffffff  off 000000
)
typeset -A layers
for pair in ${=layer_names}; do
  [[ "$pair" == *=* ]] && layers[${pair%%=*}]=${pair#*=}
done

hex_for() {
  local c="${1:l}"
  c="${c#\#}"
  if [[ -n "${colors[$c]}" ]]; then print -r -- "${colors[$c]}"
  elif [[ "$c" =~ '^[0-9a-f]{6}$' ]]; then print -r -- "$c"
  fi
}

# Runs Kontroll, keeping its error message if it fails. On a Mac, only one program
# can have the keyboard open at a time, so if another Kontroll command has it (the
# focus timer, say), wait a moment and try again.
run() {
  local out tries=0
  until out=$("$kontroll" "$@" 2>&1); do
    if [[ "$out" != *"exclusive access"* ]] || (( ++tries >= 10 )); then
      print -r -- "Kontroll: $out"
      return 1
    fi
    sleep 0.2
  done
}

messages=()
for part in "${(@s:;:)1}"; do
  words=(${=part})
  (( ${#words} )) || continue
  case "${words[1]:l}" in
    layer)
      n="${words[2]}"
      [[ -n "${layers[$n]}" ]] && n="${layers[$n]}"
      if [[ "$n" != <-> ]]; then messages+="Unknown layer: ${words[2]}"; continue; fi
      run set-layer --index "$n" && messages+="Layer $n" ;;
    color|colour)
      hex=$(hex_for "${words[2]}")
      if [[ -z "$hex" ]]; then messages+="Unknown color: ${words[2]}"; continue; fi
      run set-rgb-all --color "$hex" && messages+="All keys $hex" ;;
    key)
      hex=$(hex_for "${words[3]}")
      if [[ "${words[2]}" != <-> || -z "$hex" ]]; then messages+="Try: key 12 red"; continue; fi
      run set-rgb --led "${words[2]}" --color "$hex" && messages+="Key ${words[2]} $hex" ;;
    reset)
      run restore-rgb-leds && messages+="Lighting restored" ;;
    brighter)
      run increase-brightness && messages+="Brighter" ;;
    dimmer)
      run decrease-brightness && messages+="Dimmer" ;;
    *)
      messages+="Unknown command: ${words[1]}. Try layer, color, key, reset, brighter or dimmer." ;;
  esac
done

print -r -- "${(j:. :)messages}"
