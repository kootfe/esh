#!/bin/zsh
should_exit=0
_mode="normal"
key=""
tl=0
cps=5
cpt=0
typeset -ga file

current_line() {
  echo $((tl + cpt))
}

move_currsor() {
  printf "\e[%d;%dH" "$cpt" "$cps"
}

save_file() {
  printf "%s\n" "${file[@]}" >"$1"
}

draw_file() {
  printf "\033[2J\033[H"
  for ((i = 0; i < $((LINES - 2)); i++)); do
    printf "%-3s| %s\n" "$((tl + i))" "${file[$((tl + i))]}"
  done
  echo "-----------------------"
  echo $_mode
  move_currsor
}

normal_handle() {
  case "$key" in
  w)
    save_file "$1"
    ;;
  q)
    should_exit=1
    ;;
  i)
    _mode="insert"
    local ln=$(current_line)
    local line_len=${#file[$ln]}
    local max_col=$((line_len + 5))
    ((cps > max_col)) && cps=$max_col
    ;;
  j)
    ((cpt += 1))
    if [[ $cpt -ge $(($LINES - 2)) ]]; then
      ((tl += 1))
      ((cpt = LINES - 3))
    fi
    ;;
  k)
    ((cpt -= 1))
    ((cpt < 0)) && cpt=0
    if [[ $cpt -le 0 ]]; then
      ((tl -= 1))
      ((tl < 0)) && tl=0
      cpt=1
    fi
    ;;
  l)
    ((cps += 1))
    ;;
  h)
    ((cps -= 1))
    ((cps < 5)) && ((cps = 5))
    ;;
  g)
    ((tl = 0))
    ((cpt = 0))
    ;;
  1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9)
    local ext="$key"
    local e
    while true; do
      read -rk 1 e
      if [[ "$e" =~ ^[0-9]$ ]]; then
        ext="${ext}${e}"
      else
        break
      fi
    done
    local cnt=$((ext)) # force numeric

    while ((cnt > 0)); do
      key="$e"
      normal_handle
      ((cnt--))
    done
    ;;
  esac
}

insert_handle() {
  local ln=$(current_line)
  local line="${file[$ln]}"

  case "$key" in
  ESC)
    _mode="normal"
    ;;
  $'\x7f' | $'\b')
    local col=$((cps - 5))
    if ((col > 0)); then
      file[$ln]="${line:0:$((col - 1))}${line:$col}"
      ((cps > 5)) && ((cps--))
      return
    fi

    if ((ln > 1)); then
      local prev="${file[$((ln - 1))]}"
      local prev_len=${#prev}

      file[$((ln - 1))]="${prev}${line}"
      file=(
        "${file[@]:0:$((ln - 1))}"
        "${file[@]:$((ln))}"
      )
      ((cpt--))
      ((cps = prev_len + 5))

      if ((cpt < 0)); then
        ((tl--))
        ((tl < 0)) && tl=0
        cpt=0
      fi
    fi
    ;;
  $'\n' | $'\r')
    local col=$((cps - 5))
    local before="${line:0:$col}"
    local after="${line:$col}"
    file=(
      "${file[@]:0:$((ln - 1))}"
      "${before}"
      "${after}"
      "${file[@]:$((ln))}"
    )
    ((cpt++))
    cps=5
    if ((cpt >= LINES - 2)); then
      ((tl++))
      cpt=$((LINES - 3))
    fi
    ;;
  *)
    local col=$((cps - 5))
    file[$ln]="${line:0:$col}${key}${line:$col}"
    ((cps++))
    ;;
  esac
}

handle_file() {
  local path="$1"
  file=("${(@f)$(
    /bin/cat -- "$path"
    echo x
  )}")
  file[-1]=()
  while [[ $should_exit -eq 0 ]]; do
    draw_file
    read -rk 1 key
    if [[ "$key" == $'\e' ]]; then key="ESC"; fi
    case "$_mode" in
    normal)
      normal_handle "$path"
      ;;
    insert)
      insert_handle
      ;;
    *)
      ;;
    esac
  done
}
