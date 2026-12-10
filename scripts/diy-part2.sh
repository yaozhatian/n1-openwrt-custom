#!/bin/bash
# ==============================================================================
# diy-part2.sh: feeds 安装完成后执行，负责默认配置定制与预置 OpenClash 内核
# ==============================================================================
set -e

LAN_IP="${CUSTOM_LAN_IP:-192.168.10.1}"
WIFI_SSID="${CUSTOM_WIFI_SSID:-N1-OpenWrt-5G}"
WIFI_KEY="${CUSTOM_WIFI_KEY:-12345678}"

echo ">>> [diy-part2] 设置默认后台 IP 为 ${LAN_IP}，主机名为 Phicomm-N1..."
sed -i "s/192\.168\.1\.1/${LAN_IP}/g" package/base-files/files/bin/config_generate
sed -i "s/ImmortalWrt/Phicomm-N1/g" package/base-files/files/bin/config_generate

echo ">>> [diy-part2] 设置默认主题为 Argon..."
sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile 2>/dev/null || true

echo ">>> [diy-part2] 注入自定义参数到首次启动脚本 (99-n1-wifi-router)..."
INIT_SCRIPT="files/etc/uci-defaults/99-n1-wifi-router"
if [ -f "$INIT_SCRIPT" ]; then
  sed -i "s|__LAN_IP__|${LAN_IP}|g" "$INIT_SCRIPT"
  sed -i "s|__WIFI_SSID__|${WIFI_SSID}|g" "$INIT_SCRIPT"
  sed -i "s|__WIFI_KEY__|${WIFI_KEY}|g" "$INIT_SCRIPT"
  chmod 755 "$INIT_SCRIPT"
fi

echo ">>> [diy-part2] 预置 OpenClash Mihomo (Meta) ARM64 内核，避免首次使用无法在线下载..."
mkdir -p files/etc/openclash/core
META_URL="https://raw.githubusercontent.com/vernesong/OpenClash/core/master/meta/clash-linux-arm64.tar.gz"
if curl -fsSL --retry 3 "$META_URL" -o /tmp/clash-meta.tar.gz; then
  tar -xzf /tmp/clash-meta.tar.gz -C files/etc/openclash/core/
  if [ -f files/etc/openclash/core/clash ]; then
    mv files/etc/openclash/core/clash files/etc/openclash/core/clash_meta
  fi
  chmod +x files/etc/openclash/core/clash_meta || true
  rm -f /tmp/clash-meta.tar.gz
  echo ">>> [diy-part2] OpenClash Mihomo 内核预置成功。"
else
  echo ">>> [diy-part2] 警告：OpenClash 内核预下载失败，不影响固件编译，刷机后可在后台手动上传或在线下载。"
fi

echo ">>> [diy-part2] 完成。"
