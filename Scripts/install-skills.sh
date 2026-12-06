#!/bin/zsh
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SOURCE="${SLATE_SKILLS_SOURCE:-$ROOT/Skills}"
STORE="${SLATE_SKILLS_STORE:-$HOME/Library/Application Support/Slate/skills}"
typeset -A FOLDER_OF=(
  claude "${SLATE_CLAUDE_SKILLS:-$HOME/.claude/skills}"
  copilot "${SLATE_COPILOT_SKILLS:-$HOME/.copilot/skills}"
)
typeset -A TITLE_OF=(
  claude "Claude Code"
  copilot "Copilot"
)
typeset -A AGENTS_OF=(
  slate "claude copilot"
  slate-task "claude"
)

refresh_store() {
  if [[ ! -d "$SOURCE" ]]; then
    echo "Skipped the skills: $SOURCE is not there."
    return 1
  fi
  if [[ -z "${STORE:t}" || "$STORE" == "$HOME" || "$STORE" == "/" ]]; then
    echo "Skipped the skills: $STORE is not a folder for them."
    return 1
  fi
  mkdir -p "${STORE:h}" 2>/dev/null
  rm -rf "$STORE.new" "$STORE.old"
  if ! cp -R "$SOURCE" "$STORE.new" 2>/dev/null; then
    rm -rf "$STORE.new"
    echo "Could not copy the skills from $SOURCE to $STORE."
    return 1
  fi
  if [[ -e "$STORE" || -L "$STORE" ]] && ! mv "$STORE" "$STORE.old" 2>/dev/null; then
    rm -rf "$STORE.new"
    echo "Could not replace the skills in $STORE."
    return 1
  fi
  if ! mv "$STORE.new" "$STORE" 2>/dev/null; then
    [[ -e "$STORE.old" ]] && mv "$STORE.old" "$STORE"
    echo "Could not replace the skills in $STORE."
    return 1
  fi
  rm -rf "$STORE.old"
}

link_skill() {
  local name="$1" agent="$2"
  local folder="${FOLDER_OF[$agent]}"
  local place="$folder/$name"
  local target="$STORE/$name"
  [[ -d "${folder:h}" ]] || return 0
  if [[ ! -d "$target" ]]; then
    echo "The skill $name is not in $SOURCE."
    return 0
  fi
  if [[ -L "$place" ]]; then
    local old="$(readlink "$place")"
    if [[ "$old" == "$target" ]]; then
      return 0
    fi
    if [[ "${old%/}" == */Skills/$name ]]; then
      if ln -sfn "$target" "$place" 2>/dev/null; then
        echo "The skill $name now comes from the installed Slate. It pointed at $old."
      else
        echo "Could not link the skill $name at $place."
      fi
      return 0
    fi
    echo "Left $place alone: it is a link to $old."
    return 0
  fi
  if [[ -e "$place" ]]; then
    echo "Left $place alone: it was not made by Slate."
    return 0
  fi
  if mkdir -p "$folder" 2>/dev/null && ln -s "$target" "$place" 2>/dev/null; then
    echo "Installed the skill $name for ${TITLE_OF[$agent]}."
  else
    echo "Could not link the skill $name at $place."
  fi
}

report_removed() {
  local agent folder link old
  for agent in ${(ko)FOLDER_OF}; do
    folder="${FOLDER_OF[$agent]}"
    [[ -d "$folder" ]] || continue
    for link in "$folder"/*(N@); do
      old="$(readlink "$link")"
      [[ "$old" == "$STORE/"* && ! -e "$old" ]] || continue
      echo "The skill ${link:t} is no longer part of Slate. Left the link $link: remove it when you like."
    done
  done
}

main() {
  refresh_store || return 0
  local name agent
  for name in ${(ko)AGENTS_OF}; do
    for agent in ${=AGENTS_OF[$name]}; do
      link_skill "$name" "$agent"
    done
  done
  report_removed
}

main
exit 0
