#!/bin/zsh

get_start_mode() {
  local path="$1"
  local out="err"

  if [[ -z "$path" ]]; then
    out="dir"
  elif [[ -f "$path" ]]; then
    out="file"
  elif [[ -d "$path" ]]; then
    out="dir"
  fi

  echo "$out"
}
