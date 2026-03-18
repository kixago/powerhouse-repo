# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake git-r3

DESCRIPTION="Hyprland implementation of the org.freedesktop.impl.portal.RemoteDesktop portal"
HOMEPAGE="https://github.com/gac3k/xdg-desktop-portal-hypr-remote"

EGIT_REPO_URI="https://github.com/gac3k/xdg-desktop-portal-hypr-remote.git"
EGIT_BRANCH="main"

LICENSE="MIT"
SLOT="0"
KEYWORDS=""

BDEPEND="
	dev-libs/wayland
	virtual/pkgconfig
"

DEPEND="
	dev-libs/libei
	dev-libs/wayland
	dev-libs/wayland-protocols
	dev-cpp/sdbus-c++
"
RDEPEND="${DEPEND}"

src_prepare() {
	eapply "${FILESDIR}/sdbus2-fix.patch"
	eapply_user
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DDEVELOPMENT_MODE=OFF
		-DSYSTEMD_SERVICES=OFF
	)
	cmake_src_configure
}
