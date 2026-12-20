# Distributed under the terms of the GNU General Public License v2
# Plum replaces brise, the old database package that many distributions currently use
EAPI="7"

inherit user

DESCRIPTION="Rime configuration manager and input schema repository"
HOMEPAGE="https://rime.im/ https://github.com/rime/plum"
SRC_URI="
	https://github.com/rime/plum/archive/29c04710406b1bb6be0c7c49ac19fbcc0dbbdbc2.tar.gz -> rime-plum-20261216.tar.gz
	https://github.com/rime/rime-bopomofo/archive/03edcf12bc5bcabf79a876eefc849943e8323eda.tar.gz -> bopomofo.tar.gz
	https://github.com/rime/rime-cangjie/archive/09f8650c378229eeeb720f8e4a00eccb36175382.tar.gz -> cangjie.tar.gz
	https://github.com/rime/rime-essay/archive/231c194e114d0cdd33cb8efb436d31faac55b8bc.tar.gz -> essay.tar.gz
	https://github.com/rime/rime-luna-pinyin/archive/f37b542c8cc41e79682e5e3040154ce6e3f17ff8.tar.gz -> luna-pinyin.tar.gz
	https://github.com/rime/rime-prelude/archive/f84155789a78912f7b7dada7549618a7146345b7.tar.gz -> prelude.tar.gz
	https://github.com/rime/rime-quick/archive/b398117c9bd6c844a3ba9eda19a5ce97308e7d75.tar.gz -> quick.tar.gz
	https://github.com/rime/rime-stroke/archive/f82e1d854e8bed022a743e6bbdeb798b6193ce07.tar.gz -> stroke.tar.gz
	https://github.com/rime/rime-terra-pinyin/archive/9883eb491ee51be286767c48999a47b6749fdba6.tar.gz -> terra-pinyin.tar.gz"

LICENSE="GPL-3 LGPL-3"
SLOT="0"
KEYWORDS="*"

DEPEND="app-i18n/librime"
RDEPEND="${DEPEND}"

pkg_setup() {
	# Create the rime group
	enewgroup "rime"
}

src_unpack() {
	unpack ${A}
	mv "${WORKDIR}"/plum-* "${S}"
}

src_compile() {
	echo "Nothing to compile"
}

src_install() {
	# create directories and files that are needed
	mkdir -p ${ED}/usr/bin/
	mkdir -p ${ED}/usr/share/rime-data
	mkdir -p ${ED}/var/lib/plum
	mkdir -p ${ED}/etc

	# Install the plum source code to /var/lib, the source is required for plum to actually function.
	# There is no standard directory for installing the plum source, instead it is defined by an
	# environment variable. Logically it should be under /var/lib so that's where I put it
	cp "${S}"/* "${ED}"/var/lib/plum -r

	# Copy the script from the source to the binary directory
	cp ${ED}/var/lib/plum/rime-install ${ED}/usr/bin/rime-install

	# Install the data for rime, we cannot use the rime-install package manager since we don't have internet access so we use
	# tarballs provided from artifacts that comprise the minimal package set
	for directory in "${WORKDIR}"/*/; do
		cp -f "${directory}"*.yaml "${directory}"*.txt "${ED}"/usr/share/rime-data &> /dev/null
	done

	# install the plum_dir environment variable
	echo "plum_dir=\"/var/lib/plum\"" >> "${ED}"/etc/environment

	# Manage permissions here
	fowners -R :rime /var/lib/plum/
	fperms -R g+w+s /var/lib/plum/
}

pkg_postinst() {
	elog "To use rime please add yourself to the \"rime\" group to have access"
	elog "to the \"rime-install\" executable. This application is the new"
	elog "database + micro package manager for rime. For more information"
	elog "visit our rime page at:"
	elog "https://www.funtoo.org/Package:IBus/Chinese/rime"
	elog "For more information on how to use the package manager head to the"
	elog "\"Bundled input methods and installing additional ones\" paragraph"
}