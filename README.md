# Apache HTTP Server packaging

This recipe rebuilds the Debian Trixie amd64 source package `apache2` at `2.4.72-1~deb13u1` without downstream patches.

[Package CI](.github/workflows/package-ci.yml) runs on pushes to `main` and builds the targets pinned at the pushed branch tip. These checks use a temporary signed APT repository.

Package CI builds the recipe and verifies a signed APT install. The installed Apache check validates the default configuration and serves a file over loopback HTTP. CI also compares advisory scans for the distro package and rebuild.

The [Debian main snapshot](https://snapshot-fastly.debian.org/archive/debian/20261211T144208Z/) pins main and updates dependencies. The [Debian security snapshot](https://snapshot-fastly.debian.org/archive/debian-security/20261211T175413Z/) pins the source, vendor binaries, and security dependencies. CI retains verified source and toolchain reports. These builds are for CI testing only.
