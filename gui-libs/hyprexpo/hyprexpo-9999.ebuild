# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson git-r3

DESCRIPTION="Hyprland plugin for workspace overview/expo"
HOMEPAGE="https://github.com/hyprwm/hyprland-plugins"

EGIT_REPO_URI="https://github.com/hyprwm/hyprland-plugins.git"
EGIT_BRANCH="main"

LICENSE="BSD"
SLOT="0"
KEYWORDS=""

DEPEND="
	>=gui-wm/hyprland-0.54
	x11-libs/pixman
	x11-libs/libdrm
	x11-libs/pango
	dev-libs/libinput
	virtual/libudev
	dev-libs/wayland
	x11-libs/libxkbcommon
"
RDEPEND="${DEPEND}"

S="${WORKDIR}/${P}/hyprexpo"

src_configure() {
	meson_src_configure
}

src_compile() {
	meson_src_compile
}

src_install() {
	insinto /usr/lib64/hyprland
	doins "${BUILD_DIR}/libhyprexpo.so"
}
