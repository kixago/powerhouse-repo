# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3

DESCRIPTION="JSX and reactivity for GNOME JavaScript (GJS)"
HOMEPAGE="https://github.com/Aylur/gnim"
EGIT_REPO_URI="https://github.com/Aylur/gnim.git"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

IUSE="gtk3 gtk4 gnome"
REQUIRED_USE="|| ( gtk3 gtk4 gnome )"

RDEPEND="
    dev-libs/gjs
    dev-libs/glib:2
"

BDEPEND="
    net-libs/nodejs[npm]
    dev-libs/glib:2
"

src_unpack() {
    git-r3_src_unpack

    cd "${S}" || die
    npm install --ignore-scripts || die "npm install failed"
}

src_compile() {
    cd "${S}" || die
    export PATH="${S}/node_modules/.bin:${PATH}"
    bash scripts/build.sh || die "build failed"
}

src_install() {
    insinto /usr/share/ags/js/node_modules/gnim
    doins -r dist
    doins package.json

    if ! use gtk4; then
        rm -rf "${ED}/usr/share/ags/js/node_modules/gnim/dist/gtk4" || die
    fi

    if ! use gtk3; then
        rm -rf "${ED}/usr/share/ags/js/node_modules/gnim/dist/gtk3" || die
    fi

    if ! use gnome; then
        rm -rf "${ED}/usr/share/ags/js/node_modules/gnim/dist/gnome" || die
    fi
}
