# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

# 2.0.0 起上游由 Python 重写为 C++（CMake 构建，依赖 caelestia-lib + ftxui），
# Python/distutils-r1 配方（1.1.4 及以前）不再适用。
GIT_REV="1d30663744b1dd0eab9379806a01b94839355265"

DESCRIPTION="Main control script for the Caelestia dotfiles"
HOMEPAGE="https://github.com/caelestia-dots/cli"
SRC_URI="https://github.com/caelestia-dots/cli/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/cli-${PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	dev-cpp/ftxui
	dev-qt/qtbase:6[dbus,gui,network]
	gui-libs/caelestia-lib
"
RDEPEND="
	${DEPEND}
	app-misc/cliphist
	app-shells/bash
	gui-apps/fuzzel
	gui-apps/grim
	gui-apps/slurp
	gui-apps/swappy
	gui-apps/wl-clipboard
	media-video/ffmpeg
	media-video/gpu-screen-recorder
	x11-misc/xdg-utils
"

src_configure() {
	local mycmakeargs=(
		-DVERSION="${PV}"
		-DGIT_REVISION="${GIT_REV}"
		-DDISTRIBUTOR="Gentoo (local overlay)"
		-DBUILD_TESTING=OFF
	)
	cmake_src_configure
}
