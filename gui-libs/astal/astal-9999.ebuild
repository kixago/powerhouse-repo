# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 vala xdg

DESCRIPTION="Astal widget library for Wayland shells"
HOMEPAGE="https://github.com/Aylur/astal"
EGIT_REPO_URI="https://github.com/Aylur/astal.git"
EGIT_BRANCH="main"

LICENSE="LGPL-2.1"
SLOT="0"
KEYWORDS="~amd64"

IUSE="+gtk4 gtk3 apps auth battery bluetooth cava greet hyprland mpris network notifd powerprofiles river tray wireplumber +introspection"

REQUIRED_USE="|| ( gtk3 gtk4 )"

DEPEND="
        dev-libs/glib:2
        dev-libs/gobject-introspection
        dev-libs/gjs
        net-libs/nodejs
        gtk3? (
                x11-libs/gtk+:3
                gui-libs/gtk-layer-shell
        )
        gtk4? (
                gui-libs/gtk:4
                gui-libs/gtk4-layer-shell
        )
        auth? ( sys-libs/pam )
        battery? ( sys-power/upower )
        network? ( net-misc/networkmanager[introspection] )
        powerprofiles? ( sys-power/power-profiles-daemon )
        wireplumber? ( media-video/wireplumber )
        tray? ( dev-libs/appmenu-glib-translator )
"
RDEPEND="${DEPEND}"
BDEPEND="
        $(vala_depend)
        dev-lang/vala[valadoc]
        dev-build/meson
        dev-build/ninja
"

ASTAL_OPTIONAL_MODULES=(
        apps auth battery bluetooth cava greet hyprland mpris
        network notifd powerprofiles river tray wireplumber
)

# Your original, brilliant function to find slotted Vala tools
_get_vala_tool() {
        local tool="$1"
        if [[ -x "/usr/bin/${tool}" ]]; then
                echo "/usr/bin/${tool}"
                return
        fi
        local versioned
        versioned=$(find /usr/bin -maxdepth 1 -name "${tool}-*" -executable 2>/dev/null | sort -V | tail -n1)
        if [[ -n ${versioned} ]]; then
                echo "${versioned}"
                return
        fi
        echo "${tool}"
}

src_prepare() {
        default

        # 1. Setup vapigen/valac for Meson (fixes wireplumber)
        vala_setup

        # 2. Inject the absolute path of valadoc into gir.py (fixes Astal IO)
        local valadoc_bin="$(_get_vala_tool valadoc)"
        einfo "Patching gir.py files to use ${valadoc_bin}"
        local girpy
        while IFS= read -r girpy; do
                sed -i \
                        -e "s|os.getenv(\"VALADOC\", \"valadoc\")|\"${valadoc_bin}\"|g" \
                        -e 's|check=True,|check=False,|g' \
                        "${girpy}" || die "Failed to patch ${girpy}"
        done < <(find "${S}" -name gir.py)
}

src_configure() { :; }

_build_and_stage_module() {
        local mod_path="$1"
        local mod_name="$2"

        einfo "Building ${mod_name}..."
        pushd "${mod_path}" >/dev/null || die

meson setup \
    --prefix=/usr \
    --libdir=lib64 \
    --buildtype=plain \
    "${WORKDIR}/${P}-build/${mod_name}" . || die "meson setup ${mod_name} failed"

        meson compile -C "${WORKDIR}/${P}-build/${mod_name}" || die "meson compile ${mod_name} failed"
        DESTDIR="${STAGE}" meson install -C "${WORKDIR}/${P}-build/${mod_name}" || die "meson stage install ${mod_name} failed"

        popd >/dev/null || die

        find "${STAGE}/usr/lib64/pkgconfig" -name "*.pc" -exec sed -i -e "s|^prefix=.*|prefix=${STAGE}/usr|" {} +
}

src_compile() {
        export STAGE="${T}/stage"

        rm -rf "${STAGE}" && mkdir -p "${STAGE}" || die

        _build_and_stage_module "${S}/lib/astal/io" "io"

        if [[ -d "${S}/lib/wayland-glib" ]]; then
                _build_and_stage_module "${S}/lib/wayland-glib" "wayland-glib"
        fi

        export PKG_CONFIG_PATH="${STAGE}/usr/lib64/pkgconfig${PKG_CONFIG_PATH:+:${PKG_CONFIG_PATH}}"
        export GI_TYPELIB_PATH="${STAGE}/usr/lib64/girepository-1.0${GI_TYPELIB_PATH:+:${GI_TYPELIB_PATH}}"
        export XDG_DATA_DIRS="${STAGE}/usr/share:/usr/share${XDG_DATA_DIRS:+:${XDG_DATA_DIRS}}"
        export LD_LIBRARY_PATH="${STAGE}/usr/lib64${LD_LIBRARY_PATH:+:${LD_LIBRARY_PATH}}"
        export LIBRARY_PATH="${STAGE}/usr/lib64${LIBRARY_PATH:+:${LIBRARY_PATH}}"
        export C_INCLUDE_PATH="${STAGE}/usr/include${C_INCLUDE_PATH:+:${C_INCLUDE_PATH}}"
        export CPLUS_INCLUDE_PATH="${STAGE}/usr/include${CPLUS_INCLUDE_PATH:+:${CPLUS_INCLUDE_PATH}}"

        if use gtk4; then
                _build_and_stage_module "${S}/lib/astal/gtk4" "gtk4"
        fi

        if use gtk3; then
                _build_and_stage_module "${S}/lib/astal/gtk3" "gtk3"
        fi

        local mod
        for mod in "${ASTAL_OPTIONAL_MODULES[@]}"; do
                if use "${mod}"; then
                        _build_and_stage_module "${S}/lib/${mod}" "${mod}"
                fi
        done
}

src_install() {
        local ASTAL_BUILD="${WORKDIR}/${P}-build"

        meson install -C "${ASTAL_BUILD}/io" --destdir="${D}" || die

        if [[ -d "${ASTAL_BUILD}/wayland-glib" ]]; then
                meson install -C "${ASTAL_BUILD}/wayland-glib" --destdir="${D}" || die
        fi

        if use gtk4; then
                meson install -C "${ASTAL_BUILD}/gtk4" --destdir="${D}" || die
        fi

        if use gtk3; then
                meson install -C "${ASTAL_BUILD}/gtk3" --destdir="${D}" || die
        fi

        local mod
        for mod in "${ASTAL_OPTIONAL_MODULES[@]}"; do
                if use "${mod}"; then
                        meson install -C "${ASTAL_BUILD}/${mod}" --destdir="${D}" || die "meson install ${mod} failed"
                fi
        done
}

pkg_postinst() {
    xdg_pkg_postinst
    if command -v glib-compile-schemas &>/dev/null; then
        glib-compile-schemas /usr/share/glib-2.0/schemas/ || die
    fi
}

pkg_postrm() {
    xdg_pkg_postrm
    if command -v glib-compile-schemas &>/dev/null; then
        glib-compile-schemas /usr/share/glib-2.0/schemas/ || die
    fi
}
