#!/usr/bin/env bash

# Copyright (c) 2021-2026 tteck
# Author: tteck (tteckster)
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://redis.io/

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt install -y apt-transport-https
msg_ok "Installed Dependencies"

msg_info "Setting up Redis Repository"
setup_deb822_repo \
  "redis" \
  "https://packages.redis.io/gpg" \
  "https://packages.redis.io/deb" \
  "trixie"
msg_ok "Setup Redis Repository"

msg_info "Setting up Redis"
$STD apt install -y redis

read -rp "Allow remote Redis access? (default: no) [y/N]: " ALLOW_REDIS_REMOTE
ALLOW_REDIS_REMOTE="${ALLOW_REDIS_REMOTE,,}" # lowercase

if [[ "$ALLOW_REDIS_REMOTE" == "y" ]]; then
    msg_info "Configuring Redis for remote access"
    sed -i 's/^bind .*/bind 0.0.0.0/' /etc/redis/redis.conf
    sed -i 's/^protected-mode .*/protected-mode no/' /etc/redis/redis.conf
    msg_ok "Redis configured for remote access"
else
    msg_info "Keeping Redis local-only (default)"
    sed -i 's/^bind .*/bind 127.0.0.1/' /etc/redis/redis.conf
    sed -i 's/^protected-mode .*/protected-mode yes/' /etc/redis/redis.conf
    msg_ok "Redis restricted to localhost"
fi

systemctl enable -q --now redis-server
msg_ok "Setup Redis"

motd_ssh
customize
cleanup_lxc
