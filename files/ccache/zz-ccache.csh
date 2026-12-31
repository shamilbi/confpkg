#!/bin/csh
# Put the ccache symlink tree at the head of the $PATH where it can masquerade
# as the compiler. To enable it, make this profile script executable.
set path = ( /usr/lib/ccache/bin $path )
