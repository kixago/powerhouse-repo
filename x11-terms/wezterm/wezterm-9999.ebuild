# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cargo git-r3 desktop xdg

DESCRIPTION="A GPU-accelerated cross-platform terminal emulator and multiplexer"
HOMEPAGE="https://wezfurlong.org/wezterm/"

EGIT_REPO_URI="https://github.com/wez/wezterm.git"
EGIT_BRANCH="main"
EGIT_SUBMODULES=("*")

LICENSE="MIT"
SLOT="0"
KEYWORDS=""
IUSE="wayland"

DEPEND="
	dev-libs/openssl:=
	media-libs/fontconfig:=
	media-libs/freetype:=
	media-libs/harfbuzz:=
	media-libs/mesa[egl(+)]
	net-libs/libssh2
	sys-apps/dbus
	sys-libs/zlib:=
	x11-libs/libX11
	x11-libs/libxcb:=
	x11-libs/libxkbcommon[X,wayland?]
	x11-libs/xcb-util
	x11-libs/xcb-util-image
	x11-libs/xcb-util-keysyms
	x11-libs/xcb-util-wm
	x11-misc/xkeyboard-config
	wayland? (
		dev-libs/wayland
	)
"
RDEPEND="
	${DEPEND}
	media-fonts/jetbrains-mono
	media-fonts/roboto
"
BDEPEND="
	dev-build/cmake
	dev-lang/python
	virtual/pkgconfig
	|| ( >=dev-lang/rust-1.75 >=dev-lang/rust-bin-1.75 )
"

# Disable LTO - causes issues with wezterm
QA_FLAGS_IGNORED="
	usr/bin/wezterm
	usr/bin/wezterm-gui
	usr/bin/wezterm-mux-server
	usr/bin/strip-ansi-escapes
	usr/bin/open-wezterm-here
"

src_unpack() {
	git-r3_src_unpack
	cargo_live_src_unpack
}

src_prepare() {
	default
	# Use system fonts instead of vendored
	sed -i 's/"vendored-fonts", //' wezterm-gui/Cargo.toml || die
}

src_configure() {
	export LIBSSH2_SYS_USE_PKG_CONFIG=1
	# Disable LTO for this package
	filter-flags '-flto*'
	cargo_src_configure --features distro-defaults
}

src_compile() {
	export LIBSSH2_SYS_USE_PKG_CONFIG=1
	cargo_src_compile
}

src_install() {
	# Binaries
	dobin target/release/wezterm
	dobin target/release/wezterm-gui
	dobin target/release/wezterm-mux-server
	dobin target/release/strip-ansi-escapes
	dobin assets/open-wezterm-here

	# Desktop file and icon
	domenu assets/wezterm.desktop
	newicon -s 128 assets/icon/terminal.png wezterm.png

	# Shell completions
	insinto /usr/share/bash-completion/completions
	newins assets/shell-completion/bash wezterm

	insinto /usr/share/zsh/site-functions
	newins assets/shell-completion/zsh _wezterm

	insinto /usr/share/fish/vendor_completions.d
	newins assets/shell-completion/fish wezterm.fish

	# Shell integration
	insinto /etc/profile.d
	doins assets/shell-integration/wezterm.sh

	# Docs
	dodoc README.md
	insinto /usr/share/licenses/${PN}
	doins LICENSE.md
}
