#!/bin/bash

# shellcheck disable=SC2154,SC2155,SC2034,SC1091
# SC2154 (warning): Var is referenced but not assigned.
# a=$(...): SC2155 (warning): Declare and assign separately to avoid masking return values.
# SC2034 (warning): Var appears unused. Verify use (or export if used externally).
# SC1091 (info): Not following: ./.local.sh was not specified as input (see shellcheck -x).

[[ -f $Home/.local.sh ]] && . "$Home"/.local.sh

. "$Home/functions.sh" || exit 1

# installpkg dirs
PkgsAdmDir=/var/lib/pkgtools
PkgsLogDir=/var/log/pkgtools
PkgsDir=$PkgsAdmDir/packages
PkgsScriptsDir=$PkgsAdmDir/scripts
# confpkg dir
PkgsLddDir=$PkgsAdmDir/ldd

X=1
WAYLAND=1
KDE=
ALSA=1
WEBKIT=
GTK2=
DOC=1 # /usr/doc
GTK_DOC= # /usr/share/gtk-doc
GPL3=1 # GPL v3 is acceptable

PULSE=
PIPEWIRE=1
JACK=
AALIB=
POSTGRESQL=
IEEE1394= # dc1394, dv1394
RTMP= # librtmp
SPEEX= # The Speex codec has been obsoleted by Opus, https://www.speex.org/

SELINUX=
AUDIT=

# Slackware
# Automatically determine the architecture we're building on:
Arch=$(uname -m)
case $Arch in
    i?86) Arch=i686 ;;
    armv7hl) ;;
    arm*) Arch=arm ;;
    *) ;;
esac
case $Arch in
    arm*) Host="$Arch-slackware-linux-gnueabi" ;;
    *) Host="$Arch-slackware-linux" ;;
esac

LibSuffix=
[[ $Arch = "x86_64" ]] && LibSuffix="64"
LibName=lib$LibSuffix
LibDir=/usr/$LibName

PAM=
if [[ -L /$LibName/libpam.so ]]; then
    PAM=1
fi

ELOGIND=
if [[ -x /$LibName/elogind/elogind ]]; then
    ELOGIND=1
fi

Prefix=/usr
Etc=/etc
ShareDir=/usr/share
IncludeDir=/usr/include
FontsDir=/usr/share/fonts
PerlLibDir=$LibDir/perl5
GoDir=$LibDir/go
ManDir=/usr/man
InfoDir=/usr/info
DocDir0=/usr/doc
VarDir=/var

Python=python3
# BuildForPython=(python3.12 python3.14)
# BuildForPython=(python3.14)
BuildForPython=(python3.14 python3.15)

_find_utils() {
    local i

    # Editor
    for i in vim vi; do
        if [[ $(command -v $i) ]]; then
            Editor=$i
            break
        fi
    done

    # Pager
    for i in less more; do
        if [[ $(command -v $i) ]]; then
            Pager=$i
            break
        fi
    done

    # ccache
    [[ -x /usr/bin/ccache && -d $LibDir/ccache/bin ]] &&
        [[ $(command -v "$Arch-slackware-linux-cc" != "$LibDir"/ccache/bin/* ) ]] &&
        export PATH=$LibDir/ccache/bin:$PATH
}
_find_utils
unset -f _find_utils

pkg_check= # make check
pkg_strip=1 # strip files after install

PATH=$PATH:/usr/sbin:/sbin
export PATH

UserCacheDir=~/.cache/confpkg

#xdg-open "${PkgSearchURL}${Name}"
#xdg-open "https://stract.com/search?q=$Name" &
#xdg-open "https://html.duckduckgo.com/html?q=$Name" &
#xdg-open "https://www.startpage.com/sp/search?query=$Name" &
#PkgSearchURL="https://www.startpage.com/sp/search?query="
PkgSearchURL="https://html.duckduckgo.com/html?q="

DebianPackagesUrl="https://packages.debian.org"
# $DebianPackagesUrl/search?searchon=sourcenames&keywords=fakeroot
# $DebianPackagesUrl/search?searchon=names&keywords=libxine2
#DebianSearchURL="$DebianPackagesUrl/search?searchon=sourcenames&keywords="
DebianSearchURL="$DebianPackagesUrl/search?keywords="

SlackwareMirrorUrl="https://mirror.de.leaseweb.net/slackware/slackware64-current/source"
