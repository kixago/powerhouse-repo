# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 meson vala

DESCRIPTION="GLib-based library for translating DBusMenu-exported menus into GMenuModels"
HOMEPAGE="https://github.com/rilian-la-te/vala-panel-appmenu"
EGIT_REPO_URI="https://github.com/rilian-la-te/vala-panel-appmenu.git"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

DEPEND="
	>=dev-libs/glib-2.52.0:2
	x11-libs/gdk-pixbuf:2
	dev-libs/gobject-introspection
"
RDEPEND="${DEPEND}"

BDEPEND="
	$(vala_depend)
	dev-build/meson
	dev-build/ninja
	dev-util/gdbus-codegen
	dev-util/glib-utils
"

EMESON_SOURCE="${S}/subprojects/appmenu-glib-translator"

src_prepare() {
	default
	vala_setup
}
