# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 玄策 #51：1.3.0 + MR !1610 定点变体的包管理对齐（C 方案收尾）
# 源 = 上游 1.3.0 + Gentoo 两发行版补丁（复刻原 1.3.0 配方）+ venus-ring 三补丁（MR !1610）

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )
inherit meson python-any-r1

MY_P="${PN}-${P}"
SRC_URI="https://gitlab.freedesktop.org/virgl/${PN}/-/archive/${P}/${MY_P}.tar.bz2"
S="${WORKDIR}/${MY_P}"

DESCRIPTION="Library used implement a virtual 3D GPU used by qemu (1.3.0 + MR !1610 ring fixes)"
HOMEPAGE="https://virgil3d.github.io/"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="static-libs test venus vaapi video_cards_amdgpu video_cards_asahi video_cards_freedreno video_cards_intel X"
RESTRICT="!test? ( test )"

RDEPEND="
	>=x11-libs/libdrm-2.4.121
	media-libs/libepoxy[X?]
	media-libs/mesa
	venus? ( media-libs/vulkan-loader )
	vaapi? ( media-libs/libva:= )
	X? ( x11-libs/libX11 )
"
DEPEND="
	${RDEPEND}
	sys-kernel/linux-headers
"
BDEPEND="
	${PYTHON_DEPS}
	$(python_gen_any_dep "
		dev-python/pyyaml[\${PYTHON_USEDEP}]
	")
	test? (
		dev-libs/check
	)
"

PATCHES=(
	"${FILESDIR}"/${PN}-1.2.0-c23-glibc-2.43-deux.patch
	"${FILESDIR}"/${PN}-1.2.0-x86-format.patch
	"${FILESDIR}"/${PN}-1.3.0-venus-ring-1.patch
	"${FILESDIR}"/${PN}-1.3.0-venus-ring-2.patch
	"${FILESDIR}"/${PN}-1.3.0-venus-ring-3.patch
)

python_check_deps() {
	python_has_version -b "dev-python/pyyaml[${PYTHON_USEDEP}]" || return 1
}

src_configure() {
	local -a gpus=()
	use video_cards_amdgpu && gpus+=( amdgpu-experimental )
	use video_cards_asahi && gpus+=( asahi )
	use video_cards_freedreno && gpus+=( msm )
	use video_cards_intel && gpus+=( i915-experimental )

	local -a platforms=( egl )
	use X && platforms+=( glx )

	local emesonargs=(
		-Ddefault_library=$(usex static-libs both shared)
		-Ddrm-renderers=$(IFS=,; echo "${gpus[*]}")
		-Dplatforms=$(IFS=,; echo "${platforms[*]}")
		-Dvulkan-dload=false
		$(meson_use test tests)
		$(meson_use venus)
		$(meson_use vaapi video)
	)

	meson_src_configure
}

src_test() {
	meson_src_test test_virgl_gbm_resources test_fuzzer_formats
}
