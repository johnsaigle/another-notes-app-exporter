#!/bin/bash

# Change as needed
FILEPATH=~/notes/phone-todo-notes.json

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

cp FILEPATH "$SCRIPT_DIR/"
ruby "$SCRIPT_DIR/export.rb" "$SCRIPT_DIR/$(basename "$FILEPATH")"
