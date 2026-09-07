#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
template="$repo_dir/templates/nginx.conf.tmpl"

session_pattern='location = /api/auth/session {'
generic_pattern='location ~ ^/api(/|$) {'

[[ "$(grep -Fxc "        $session_pattern" "$template")" -eq 1 ]]

session_line=$(grep -Fn "$session_pattern" "$template" | cut -d: -f1)
generic_line=$(grep -Fn "$generic_pattern" "$template" | cut -d: -f1)
[[ "$session_line" -lt "$generic_line" ]]

session_block=$(sed -n "${session_line},$((session_line + 8))p" "$template")
[[ "$session_block" == *'proxy_pass http://frontend:3000;'* ]]
[[ "$session_block" != *'proxy_pass http://backend:5000;'* ]]

echo "Nginx browser-session routing tests passed"
