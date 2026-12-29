# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="A fluid, morphing desktop shell (Quickshell configuration)"
HOMEPAGE="https://github.com/caelestia-dots/shell"

# m3shapes：上游 2.4.0 起（PR #1909）拆分为独立 QML 模块，由 gui-libs/m3shapes
# 提供（usr/lib64/qt6/qml/M3Shapes），不再随本包 FetchContent 构建。
# 2.6.0 起上游新增 daemons/ 目录（电池/游戏模式/空闲抑制/快捷键），
# 已由上游 CMake 的 install(DIRECTORY ...) 覆盖，ebuild 无需额外处理。
# 2.7.0 起 scheme/通知等逻辑迁入 C++ 共享库 gui-libs/caelestia-lib
# （plugin/CMakeLists.txt 的 find_package(caelestia REQUIRED) 由它提供），
# 上游已移除旧 extras 模块与 /usr/lib/caelestia 安装逻辑。
# v2.7.0 tag 的完整 commit：上游 CMake 需要 GIT_REVISION，tarball 无 .git
GIT_REV="d7c301193da93492cb016e5e591cff1c64150c0a"

SRC_URI="https://github.com/caelestia-dots/shell/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/shell-${PV}"

LICENSE="GPL-3.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+cli"

# 构建期需要链接/查包的库
DEPEND="
	dev-qt/qtbase:6[dbus,concurrent,network,sql]
	dev-qt/qtdeclarative:6
	dev-qt/qtmultimedia:6
	dev-qt/qtshadertools:6
	gui-libs/caelestia-lib
	sci-libs/libqalculate
	media-video/pipewire
	media-libs/aubio
	media-libs/libcava
	sys-apps/lm-sensors
"
# 运行时完整依赖（含外部工具与字体）
RDEPEND="
	${DEPEND}
	>=gui-apps/quickshell-0.3.0[hyprland,pipewire,mpris,pam,session-lock,tray]
	dev-qt/qtimageformats:6
	gui-libs/m3shapes
	gui-wm/hyprland
	app-shells/bash
	app-shells/fish
	app-misc/brightnessctl
	app-misc/ddcutil
	sys-power/power-profiles-daemon
	net-misc/networkmanager
	gui-apps/swappy
	gui-apps/wl-clipboard
	media-fonts/material-symbols
	media-fonts/rubik
	media-fonts/nerd-fonts[cascadiacode,jetbrainsmono]
	cli? ( app-misc/caelestia-cli )
"
BDEPEND="virtual/pkgconfig"

src_configure() {
	local mycmakeargs=(
		-DVERSION="${PV}"
		-DGIT_REVISION="${GIT_REV}"
		-DDISTRIBUTOR="Gentoo (local overlay)"
		# 上游依赖 PCH 提供 qobject/qstring/qqmlengine/qvariant/qtimer/qpointer 等头，
		# 源码不显式 include；Gentoo eclass 默认禁用 PCH 会导致编译失败，必须恢复
		-DCMAKE_DISABLE_PRECOMPILE_HEADERS=OFF
		# QML 模块装到 Qt 的 qml 导入路径（Gentoo multilib 为 lib64，显式对齐）
		-DINSTALL_QMLDIR="${EPREFIX}/usr/lib64/qt6/qml"
		# X-OS-Config 机制要求 shell 配置在 /etc/xdg（qs -c caelestia 按 XDG_CONFIG_DIRS 查找）；
		# GNUInstallDirs 默认 SYSCONFDIR 跟随 prefix 会装成 /usr/etc，必须显式纠正
		-DINSTALL_QSCONFDIR="/etc/xdg/quickshell/caelestia"
	)
	cmake_src_configure
}
