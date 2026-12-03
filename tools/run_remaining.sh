#!/usr/bin/env bash
set -euo pipefail
cd /usr/local/google/home/linyuwei/.gemini/jetski/scratch/onsen-podcast

while true; do
  before=$(ls -1 docs/audio/*.mp3 2>/dev/null | wc -l)
  if [ "$before" -ge 190 ]; then
    echo "All 190 chapters complete!"
    break
  fi
  MAX_NEW=10 python3 -u tools/batch.py
  python3 -u tools/upload.py
  python3 tools/build_feed.py
  after=$(ls -1 docs/audio/*.mp3 2>/dev/null | wc -l)
  if [ -n "$(git status --porcelain)" ]; then
    git add -A
    git commit -m "audio batch: ${after}/190 episodes"
    git push
  fi
  if [ "$after" -eq "$before" ]; then
    echo "No new episodes produced, stopping at ${after}/190."
    break
  fi
done
