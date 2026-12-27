#!/bin/bash

echo "=========================================="
echo "执行自定义优化脚本 (diy-part2.sh)"
echo "=========================================="

# libxcrypt 兼容补丁（仅在 Makefile 存在且未注入时追加）
XCRYPT_MK="feeds/packages/libs/libxcrypt/Makefile"
if [ -f "$XCRYPT_MK" ]; then
    grep -q -- "--disable-werror" "$XCRYPT_MK" || \
        sed -i '/CONFIGURE_ARGS[[:space:]]*+=/s/$/ --disable-werror/' "$XCRYPT_MK"
    grep -q -- "-fcommon" "$XCRYPT_MK" || \
        sed -i '/TARGET_CFLAGS[[:space:]]*+=/s/$/ -fcommon/' "$XCRYPT_MK"
    echo "✅ libxcrypt 参数检查完成"
fi

# 菜单归类（仅在对应目录存在时执行）
move_menu() {
    local pkg_name="$1"
    local old_path="$2"
    local new_path="$3"
    local old_parent="$4"
    local new_parent="$5"
    local dir
    dir=$(find feeds package -type d -name "$pkg_name" 2>/dev/null | head -n 1)
    if [ -n "$dir" ]; then
        find "$dir" -type f \( -name "*.json" -o -name "*.js" -o -name "*.lua" \) \
            -exec sed -i "s|${old_path}|${new_path}|g; s|\"parent\": \"${old_parent}\"|\"parent\": \"${new_parent}\"|g" {} +
        echo "✅ ${pkg_name} 菜单已移动"
    fi
}

move_menu "luci-app-tailscale-community" "admin/services/tailscale" "admin/vpn/tailscale" "luci.services" "luci.vpn"
move_menu "luci-app-ksmbd" "admin/services/ksmbd" "admin/nas/ksmbd" "luci.services" "luci.nas"
move_menu "luci-app-openlist2" "admin/services/openlist2" "admin/nas/openlist2" "luci.services" "luci.nas"

# Rust 本地编译 LLVM
RUST_MK=$(find feeds package -type f -path "*/lang/rust/Makefile" 2>/dev/null | head -n 1)
if [ -n "$RUST_MK" ]; then
    sed -i 's/download-ci-llvm=true/download-ci-llvm=false/g' "$RUST_MK"
    echo "✅ Rust 已设置为本地编译 LLVM"
fi

# 写入 sysctl 到当前源码目录的 files/
mkdir -p files/etc/sysctl.d/
cat > files/etc/sysctl.d/99-proxy-optimize.conf << 'SYSCTL'
net.netfilter.nf_conntrack_max=32768
net.netfilter.nf_conntrack_tcp_timeout_established=3600
net.netfilter.nf_conntrack_udp_timeout=60
net.netfilter.nf_conntrack_udp_timeout_stream=120
net.core.netdev_max_backlog=2048
net.core.somaxconn=2048
net.ipv4.tcp_max_syn_backlog=2048
net.ipv4.tcp_fastopen=3
net.ipv4.tcp_slow_start_after_idle=0
net.ipv4.tcp_tw_reuse=1
net.ipv4.tcp_fin_timeout=30
net.ipv4.tcp_keepalive_time=600
net.ipv4.tcp_keepalive_intvl=15
net.ipv4.tcp_keepalive_probes=5
net.ipv4.tcp_max_tw_buckets=8192
net.core.rmem_max=4194304
net.core.wmem_max=4194304
net.ipv4.tcp_rmem=4096 131072 4194304
net.ipv4.tcp_wmem=4096 65536 4194304
net.ipv4.udp_mem=8192 12288 16384
net.ipv4.ip_local_port_range=1024 65535
SYSCTL

# 默认 LAN IP
sed -i 's/192\.168\.6\.1/192.168.30.1/g' package/base-files/files/bin/config_generate
echo "✅ diy-part2.sh 执行完成"
