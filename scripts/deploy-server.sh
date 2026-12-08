#!/bin/zsh
set -euo pipefail

repo=${0:A:h:h}
host=kutluhan@macmini-server
dir=/srv/data/apps/beyond-horizon
site=https://beyond-horizon.kutluhangil.dev
[[ -f $repo/deploy/tunnel.env ]] || { echo "deploy/tunnel.env missing" >&2; exit 1; }

ssh $host "mkdir -p $dir/site"
rsync -az --delete --exclude '.DS_Store' "$repo/beyond-horizon/" "$host:$dir/site/"
scp -q "$repo/deploy/nginx.conf" "$host:$dir/nginx.conf"

docker --context macmini compose -f "$repo/deploy/compose.yaml" up -d

for i in {1..20}; do
  if curl -fsS --max-time 5 "$site/health" >/dev/null 2>&1; then
    echo "live: $site"
    exit 0
  fi
  sleep 3
done
echo "health check failed" >&2
exit 1
