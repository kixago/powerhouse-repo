# Copyright 2020-2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8
inherit git-r3 go-module linux-info systemd tmpfiles

DESCRIPTION="Tailscale VPN client - secure mesh networking (live)"
HOMEPAGE="https://tailscale.com https://github.com/tailscale/tailscale"
EGIT_REPO_URI="https://github.com/tailscale/tailscale.git"
EGIT_BRANCH="main"

LICENSE="MIT"
SLOT="0"
IUSE="openrc systemd"

CONFIG_CHECK="~TUN"

RDEPEND="
	|| (
		net-firewall/iptables
		net-firewall/nftables
	)
	sys-apps/ethtool
"
BDEPEND=">=dev-lang/go-1.24"

RESTRICT="network-sandbox test"

src_unpack() {
	git-r3_src_unpack
	cd "${S}" || die
	ego mod download
}

src_compile() {
	local version_hash version_short version_long

	version_hash=$(git rev-parse HEAD)
	version_short=$(git describe --tags --abbrev=0 2>/dev/null || echo "9999")
	version_short="${version_short#v}"
	version_long="${version_short}-t${version_hash:0:9}"

	einfo "Building Tailscale version: ${version_long}"

	local ldflags="
		-X tailscale.com/version.longStamp=${version_long}
		-X tailscale.com/version.shortStamp=${version_short}
		-X tailscale.com/version.gitCommitStamp=${version_hash}
	"

	ego build -tags xversion -ldflags "${ldflags}" ./cmd/tailscale
	ego build -tags xversion -ldflags "${ldflags}" ./cmd/tailscaled
}

src_install() {
	dosbin tailscaled
	dobin tailscale

	if use systemd; then
		systemd_dounit cmd/tailscaled/tailscaled.service

		# UDP GRO optimization service
		systemd_newunit "${FILESDIR}/${PN}-optimize.service" ${PN}-optimize.service
	fi

	if use openrc; then
		newinitd "${FILESDIR}/${PN}d.initd" ${PN}
		newconfd "${FILESDIR}/${PN}d.confd" ${PN}
	fi

	# UDP GRO optimization script
	dosbin "${FILESDIR}/${PN}-optimize.sh"

	insinto /etc/default
	newins cmd/tailscaled/tailscaled.defaults tailscaled

	keepdir /var/lib/${PN}
	fperms 0750 /var/lib/${PN}

	newtmpfiles "${FILESDIR}/${PN}.tmpfiles" ${PN}.conf
}

pkg_postinst() {
	tmpfiles_process ${PN}.conf

	if [[ -z "${REPLACING_VERSIONS}" ]]; then
		elog ""
		elog "To start tailscale:"
		if use systemd; then
			elog "  systemctl enable --now tailscaled"
			elog ""
			elog "For optimal subnet router/exit node performance:"
			elog "  systemctl enable --now tailscale-optimize"
		fi
		if use openrc; then
			elog "  rc-service tailscale start"
			elog ""
			elog "For optimal subnet router/exit node performance:"
			elog "  /usr/sbin/tailscale-optimize.sh"
		fi
		elog ""
		elog "Then authenticate with: tailscale up"
		elog ""
	fi
}
