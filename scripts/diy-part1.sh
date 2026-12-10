#!/bin/bash
# ==============================================================================
# diy-part1.sh: 更新 feeds 之前执行，添加第三方插件源
# ==============================================================================
set -e

echo ">>> [diy-part1] 添加 PassWall 与 OpenClash 软件源..."
cat >> feeds.conf.default << 'EOF'
src-git passwall_packages https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git;main
src-git passwall https://github.com/Openwrt-Passwall/openwrt-passwall.git;main
src-git openclash https://github.com/vernesong/OpenClash.git;master
EOF

echo ">>> [diy-part1] 拉取晶晨宝盒 (luci-app-amlogic)..."
git clone --depth=1 https://github.com/ophub/luci-app-amlogic.git package/luci-app-amlogic

echo ">>> [diy-part1] 完成。"
