#!/bin/bash

mkdir -p package/custom

# 仅保留配置中启用的代理套件
rm -rf feeds/luci/applications/luci-app-passwall
git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall2.git package/custom/passwall2

# 安全防护
git clone --depth=1 https://github.com/iv7777/luci-app-authshield.git package/custom/authshield

# Go 工具链（与 24.10 分支按需核对版本）
rm -rf feeds/packages/lang/golang
git clone --depth=1 https://github.com/sbwml/packages_lang_golang -b 24.x feeds/packages/lang/golang

# 主题（与 24.10 兼容分支对齐）
git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon.git package/custom/luci-theme-argon
git clone --depth=1 https://github.com/eamonxg/luci-theme-aurora.git package/custom/luci-theme-aurora
git clone --depth=1 https://github.com/eamonxg/luci-app-aurora-config.git package/custom/luci-app-aurora-config
