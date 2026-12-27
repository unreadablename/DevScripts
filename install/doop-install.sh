#!/usr/bin/env bash

# Copyright (c) 2021-2026 community-scripts ORG
# Author: unreadablename
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://github.com/doop-design/doop

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

msg_info "Installing Dependencies"
$STD apt install -y \
  chromium \
  fonts-liberation \
  fonts-dejavu-core \
  fonts-noto-color-emoji \
  ghostscript
msg_ok "Installed Dependencies"

PG_VERSION="16" setup_postgresql
PG_DB_NAME="doop" PG_DB_USER="doop" setup_postgresql_db

fetch_and_deploy_gh_release "doop" "unreadablename/doop" "prebuild" "latest" "/opt/doop" "doop-v*-linux-$(arch_resolve "x64" "arm64").tar.gz" "v"

NODE_VERSION="$(cut -d. -f1 /opt/doop/.node-version)" setup_nodejs

msg_info "Configuring Doop"
mkdir -p /opt/doop/data
cat <<EOF >/opt/doop/.env
NODE_ENV=production
PORT=4400
DATABASE_URL=postgresql://${PG_DB_USER}:${PG_DB_PASS}@localhost:5432/${PG_DB_NAME}
BETTER_AUTH_URL=http://${LOCAL_IP}:4400
BETTER_AUTH_SECRET=$(openssl rand -hex 32)
SECRETS_ENCRYPTION_KEYS=k1:$(openssl rand -base64 32)
CHROME_PATH=/usr/bin/chromium
CHROME_NO_SANDBOX=1
EOF
chmod 600 /opt/doop/.env
msg_ok "Configured Doop"

msg_info "Creating Service"
cat <<EOF >/etc/systemd/system/doop.service
[Unit]
Description=Doop Service
After=network.target postgresql.service
Wants=postgresql.service

[Service]
Type=simple
User=root
WorkingDirectory=/opt/doop
EnvironmentFile=/opt/doop/.env
ExecStart=/usr/bin/node server/index.ts
TimeoutStopSec=20
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl enable -q --now doop
msg_ok "Created Service"

motd_ssh
customize
cleanup_lxc
