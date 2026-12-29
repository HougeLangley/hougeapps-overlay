# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="C++ Functional Terminal User Interface library (caelestia-cli TUI dependency)"
HOMEPAGE="https://github.com/ArthurSonzogni/FTXUI"
SRC_URI="https://github.com/ArthurSonzogni/FTXUI/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/FTXUI-${PV}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

src_configure() {
	local mycmakeargs=(
		-DFTXUI_BUILD_DOCS=OFF
		-DFTXUI_BUILD_EXAMPLES=OFF
		-DFTXUI_BUILD_TESTS=OFF
		-DFTXUI_ENABLE_INSTALL=ON
		-DFTXUI_ENABLE_CCACHE=OFF
	)
	cmake_src_configure
}
