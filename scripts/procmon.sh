#!/usr/bin/env bash
CONFIG_FILE="$HOME/.config/eww/config.json"
if [ -f "$CONFIG_FILE" ]; then
    SORT_OPTION=$(jq -r '.procmon.sort // "rss"' "$CONFIG_FILE")
else
    SORT_OPTION="rss"
fi 

ps -eo pid=,comm=,%cpu=,rss= --sort="-${SORT_OPTION}" \
  | awk '$3 > 0.01 || $4 > 1024 {
      printf "%s %.1f %.1f\n", $2, $3, $4/1048576
    }' \
  | jq -R -s -c '
      split("\n")
      | map(select(length > 0))
      | map(split(" ") | {name: .[0], cpu: (.[1] | tonumber), ram: (.[2] | tonumber)})
      | group_by(.name)
      | map({
          name: .[0].name,
          cpu: (map(.cpu) | add * 10 | round / 10),
          ram: (map(.ram) | add * 10 | round / 10),
          count: length
        })
      | sort_by(-.ram)
      | .[0:20]
    '
