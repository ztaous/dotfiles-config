apt_updated=false

refresh_apt() {
  if [ "$apt_updated" = false ]; then
    sudo apt-get -q update
    apt_updated=true
  fi
}

apt_candidate() {
  LC_ALL=C apt-cache policy "$1" | awk '/Candidate:/ {sub(/^[^:]*:/, "", $2); print $2}'
}

package_installed() {
  case "$ID" in
    debian|ubuntu) dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -qx "install ok installed" ;;
    fedora) rpm -q --whatprovides "$1" >/dev/null 2>&1 ;;
    arch) pacman -Q "$1" >/dev/null 2>&1 ;;
  esac
}

find_missing_packages() {
  local package
  missing=()
  for package in "$@"; do
    package_installed "$package" || missing+=("$package")
  done
}

install_linux_packages() {
  case "$ID" in
    debian|ubuntu)
      refresh_apt
      sudo apt-get -q install -y "$@"
      ;;
    fedora) sudo dnf install -y "$@" ;;
    arch) sudo pacman -Syu --needed --noconfirm "$@" ;;
  esac
}
