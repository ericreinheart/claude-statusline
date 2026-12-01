#!/bin/bash
# Prints: model · effort (only if the input has it) · context tokens and percent.
# Reads the Claude Code statusLine JSON on stdin. Needs jq.
jq -r '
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
      ("\((.context_window.total_input_tokens // 0) | k)/\((.context_window.context_window_size // 0) | k) (\($pct | floor)%)" | heat($pct))
    ] | join(" · ")'
