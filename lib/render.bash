# shellcheck shell=bash
# Render $VAR and ${VAR} placeholders without eval.

render_template() {
  local input=$1
  local strict=${2:-0}
  local out=""
  local i=0 len=${#input}
  local ch next name j

  while (( i < len )); do
    ch=${input:i:1}
    if [[ $ch != '$' ]]; then
      out+=$ch
      ((i += 1))
      continue
    fi

    if (( i + 1 >= len )); then
      out+='$'
      break
    fi

    next=${input:i+1:1}
    if [[ $next == '{' ]]; then
      j=$((i + 2))
      name=""
      while (( j < len )); do
        ch=${input:j:1}
        [[ $ch == '}' ]] && break
        name+=$ch
        ((j += 1))
      done

      if (( j >= len )); then
        out+='$'
        ((i += 1))
        continue
      fi

      if [[ ! $name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
        out+="\${$name}"
        i=$((j + 1))
        continue
      fi

      if [[ -v $name ]]; then
        out+="${!name}"
      elif (( strict )); then
        printf 'ptpl: missing variable: %s\n' "$name" >&2
        return 1
      else
        out+="\${$name}"
      fi
      i=$((j + 1))
      continue
    fi

    if [[ $next =~ [A-Za-z_] ]]; then
      j=$((i + 1))
      name=""
      while (( j < len )); do
        ch=${input:j:1}
        [[ $ch =~ [A-Za-z0-9_] ]] || break
        name+=$ch
        ((j += 1))
      done
      if [[ -v $name ]]; then
        out+="${!name}"
      elif (( strict )); then
        printf 'ptpl: missing variable: %s\n' "$name" >&2
        return 1
      else
        out+="\$$name"
      fi
      i=$j
      continue
    fi

    out+='$'
    ((i += 1))
  done

  RENDERED=$out
  return 0
}
