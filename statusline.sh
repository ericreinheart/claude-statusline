#!/bin/bash
# Prints: model · effort (only if the input has it) · context tokens and percent
# · Node version (only if node is on PATH).
# Reads the Claude Code statusLine JSON on stdin. Needs jq.
input=$(cat)

# Run node from the session's directory, so version managers that read
# .nvmrc or .node-version there report the version that project uses.
dir=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // empty')
node_version=""
if command -v node >/dev/null 2>&1; then
  node_version=$(cd "${dir:-.}" 2>/dev/null && node -v 2>/dev/null)
fi

# The version the project asks for, from the nearest .nvmrc or .node-version.
wanted=""
d="${dir:-$PWD}"
while [ -n "$d" ] && [ "$d" != "/" ]; do
  for f in .nvmrc .node-version; do
    if [ -f "$d/$f" ]; then
      wanted=$(tr -d ' \t\r\n' < "$d/$f")
      break 2
    fi
  done
  d=$(dirname "$d")
done

printf '%s' "$input" | jq -r --arg node "$node_version" --arg wanted "$wanted" '
  def k: if . >= 1000000 then ((. / 100000 | floor) / 10 | tostring) + "M"
         elif . >= 1000 then ((. / 1000 | floor | tostring) + "k")
         else tostring end;
  def blue: "\u001b[34m" + . + "\u001b[0m";
  # Green at 0%, yellow at 50%, red at 100%, in 24-bit color.
  def heat($p): ([$p, 0] | max | [., 100] | min) as $q
    | ([255, $q * 5.1] | min | floor) as $r
    | ([255, (100 - $q) * 5.1] | min | floor) as $g
    | "\u001b[38;2;\($r);\($g);0m" + . + "\u001b[0m";
  (.context_window.used_percentage // 0) as $pct
  | [ ((.model.display_name // "unknown model") | blue),
      (if .effort.level then (.effort.level | blue) else empty end),
      ("\((.context_window.total_input_tokens // 0) | k)/\((.context_window.context_window_size // 0) | k) (\($pct | floor)%)" | heat($pct)),
      # Red, with the wanted version, when node differs from the project pin.
      (if $node == "" then empty
       elif $wanted != "" and ($node | ltrimstr("v")) != ($wanted | ltrimstr("v"))
       then "\u001b[31m⬢ " + $node + " ≠ " + ($wanted | ltrimstr("v")) + "\u001b[0m"
       else "\u001b[38;2;95;160;78m⬢\u001b[0m " + $node end)
    ] | join(" · ")'
