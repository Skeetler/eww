#!/bin/bash
speedtest --accept-license --accept-gdpr -f json | jq -r '(.download.bandwidth / 125000 * 100 | round / 100 | tostring) + " Mbps"' > ~/.cache/speedtest-result
date '+%Y-%m-%d %H:%M' >> ~/.cache/speedtest-result
