#!/usr/bin/env bash
hyprctl clients -j | jq -r '.[] | "\(.workspace.id) \(.pid)"' | while read ws pid; do
  name=$(ps -p $pid -o comm= 2>/dev/null || echo "?")
  echo "$ws|$name"
done | awk -F'|' '
  {apps[$1] = apps[$1] (apps[$1] ? "\\n" : "") $2}
  END {
    for (i=1; i<=10; i++) {
      printf "{\"id\":%s,\"apps\":\"%s\"}\n", i, (apps[i] ? apps[i] : "")
    }
  }
' | jq -s -c '.'
