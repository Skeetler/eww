#!/usr/bin/env bash
CONFIG_FILE="$HOME/.config/eww/config.json"
if [ -f "$CONFIG_FILE" ]; then
    SORT_OPTION=$(jq -r '.procmon.sort // "rss"' "$CONFIG_FILE")
else
    SORT_OPTION="rss"
fi

# Get kernel memory info from /proc/meminfo
read -r kernel_total cache_total < <(awk '
/^Slab:/ {slab=$2}
/^Buffers:/ {buffers=$2}
/^Cached:/ {cached=$2}
/^KernelStack:/ {kernel_stack=$2}
/^PageTables:/ {page_tables=$2}
END {
  kernel_total = (slab + kernel_stack + page_tables) / 1048576
  cache_total = (buffers + cached) / 1048576
  printf "%.2f %.2f", kernel_total, cache_total
}
' /proc/meminfo)

ps -eo uid=,comm=,%cpu=,rss= --sort="-${SORT_OPTION}" \
  | awk '$3 > 0.01 || $4 > 1024 {
      printf "%s %s %.1f %.1f\n", $1, $2, $3, $4/1048576
    }' \
  | jq -R -s -c --arg sysprocs "Hyprland|mako|eww|at-spi|pipewire|Xwayland|dconf|systemd|dbus|wireplumber|awk|jq|ps|sd-pam|sh|bash|zsh|sleep|grep|WebKit|wl-|xdg-" \
       --arg kernel_total "$kernel_total" \
       --arg cache_total "$cache_total" '
      split("\n") | map(select(length > 0))
      | map(split(" ") | {uid: (.[0] | tonumber), name: .[1], cpu: (.[2] | tonumber), ram: (.[3] | tonumber)})
      | group_by(.name)
      | map({
          uid: .[0].uid,
          name: .[0].name,
          cpu: (map(.cpu) | add * 10 | round / 10),
          ram: (map(.ram) | add * 10 | round / 10),
          count: length,
          is_system: (.[0].uid < 1000 or (.[0].name | test($sysprocs)))
        })
      | sort_by(-.ram)
      | ([.[] | select(.is_system == false)] | .[0:20])
        + [{name: "_________", cpu: "___", ram: "___", count: 0}]
        + ([.[] | select(.is_system == true)] | .[0:10])
        + [{name: "═════════", cpu: "═══", ram: "═══", count: 0}]
        + [{name: "[kernel]", cpu: "-", ram: ($kernel_total | tonumber * 10 | round / 10), count: 0}]
        + [{name: "[buffers/cache]", cpu: "-", ram: ($cache_total | tonumber * 10 | round / 10), count: 0}]
      | map(del(.uid, .is_system))
    '
