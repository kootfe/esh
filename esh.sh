#!/bin/zsh

source ~/scripts/text_editor/esh_start.sh
source ~/scripts/text_editor/esh_file.sh

mode=$(get_start_mode "$1")


case "$mode" in
  file)
    handle_file "$1"
    ;;
  *)
    echo "WHAT"
    ;;
esac


