# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 meson

DESCRIPTION="Aylur's GTK Shell (AGS) v3"
HOMEPAGE="https://github.com/Aylur/ags"
EGIT_REPO_URI="https://github.com/Aylur/ags.git"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
    dev-libs/gjs
    dev-libs/gobject-introspection
    dev-libs/gnim[gtk4]
    gui-libs/astal[introspection]
    gui-libs/gtk4-layer-shell
    net-libs/nodejs
"

DEPEND="${RDEPEND}"

BDEPEND="
    >=dev-lang/go-1.20
    dev-build/meson
    virtual/pkgconfig
"

src_unpack() {
    git-r3_src_unpack

    cd "${S}/cli" || die
    export GOPATH="${T}/go"
    go mod vendor || die "Failed to vendor Go modules"
}

src_configure() {
    meson setup build --prefix=/usr || die
}

src_compile() {
    export GOPATH="${T}/go"
    export GOFLAGS="-mod=vendor"
    meson compile -C build || die
}

src_install() {
    DESTDIR="${D}" meson install -C build || die
}
