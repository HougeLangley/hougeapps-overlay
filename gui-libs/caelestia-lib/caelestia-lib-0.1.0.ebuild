# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

GIT_REV="4b30efa6a40e8e3268d3980a992ffa9aae1a880e"
# 上游 src/media/CMakeLists.txt 用 FetchContent 拉 m3colours（已钉 commit）；
# 构建期不联网，改为 SRC_URI 预取并通过 FETCHCONTENT_SOURCE_DIR_M3COLOURS 指过去
M3COLOURS_REV="f38b9185357d22bd1b63e7dd14c0c044c268c4cd"

DESCRIPTION="Shared C++ library for Caelestia (caelestia-shell/cli 2.x 公共运行时)"
HOMEPAGE="https://github.com/caelestia-dots/lib"
SRC_URI="
	https://github.com/caelestia-dots/lib/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/soramanew/m3colours/archive/${M3COLOURS_REV}.tar.gz -> m3colours-${M3COLOURS_REV}.tar.gz
"
S="${WORKDIR}/lib-${PV}"

LICENSE="GPL-3"
SLOT="0/0"
KEYWORDS="~amd64"

DEPEND="
	dev-cpp/tomlplusplus
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-qt/qtbase:6[dbus,gui,network,sql]
	dev-qt/qtdeclarative:6
	dev-qt/qtwayland:6
	media-video/ffmpeg
"
RDEPEND="${DEPEND}"
BDEPEND="
	dev-libs/wayland
	dev-libs/wayland-protocols
	virtual/pkgconfig
"

src_configure() {
	local mycmakeargs=(
		-DVERSION="${PV}"
		-DGIT_REVISION="${GIT_REV}"
		-DDISTRIBUTOR="Gentoo (local overlay)"
		# 上游默认 libdir/qt6/qml；显式对齐 Gentoo multilib 的 lib64
		-DINSTALL_QMLDIR="${EPREFIX}/usr/lib64/qt6/qml"
		# 不安装免口令 sudoers 规则（与上游 Nix 包一致，避免 ebuild 写入 /etc/sudoers.d）
		-DINSTALL_SUDOERS=OFF
		-DFETCHCONTENT_SOURCE_DIR_M3COLOURS="${WORKDIR}/m3colours-${M3COLOURS_REV}"
		# Gentoo cmake.eclass 默认 -DBUILD_SHARED_LIBS=ON，会把 FetchContent 进来的
		# m3colours 编成不安装的 libm3colours.so（上游仅支持顶层安装），导致
		# libcaelestia.so 留 62 个未定义 m3colours 符号（链接期才暴露）。
		# 关掉后 m3colours 为静态库并整进 libcaelestia.so（与上游默认一致）。
		-DBUILD_SHARED_LIBS=OFF
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
