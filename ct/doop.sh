#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/community-scripts/DevScripts/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")
# Copyright (c) 2021-2026 community-scripts ORG
# Author: unreadablename
# License: MIT | https://github.com/community-scripts/DevScripts/raw/main/LICENSE
# Source: https://github.com/doop-design/doop

APP="Doop"
var_tags="${var_tags:-design;ai}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-8}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
#var_arm64="${var_arm64:-no}" # unset = ask the user; set yes/no only when verified
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  if [[ ! -d /opt/doop ]]; then
    msg_error "No Doop Installation Found!"
    exit
  fi

  # the desktop app is released from the same repository as desktop-vX.Y.Z
  if check_for_gh_release "doop" "unreadablename/doop" "" "" "v"; then
    msg_info "Stopping Doop"
    systemctl stop doop
    msg_ok "Stopped Doop"

    create_backup /opt/doop/.env

    CLEAN_INSTALL=1 CLEAN_INSTALL_KEEP="data" fetch_and_deploy_gh_release "doop" "unreadablename/doop" "prebuild" "latest" "/opt/doop" "doop-v*-linux-$(arch_resolve "x64" "arm64").tar.gz" "v"

    restore_backup

    NODE_VERSION="$(cut -d. -f1 /opt/doop/.node-version)" setup_nodejs

    msg_info "Starting Doop"
    systemctl start doop
    msg_ok "Started Doop"
    msg_ok "Updated successfully!"
  fi
  exit
}

start
build_container
description

msg_ok "Completed Successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:4400${CL}"
