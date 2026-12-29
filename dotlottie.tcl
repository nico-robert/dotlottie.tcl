# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.
# A binding for the C API of (https://github.com/LottieFiles/dotlottie-rs)

# 27-Dec-2026 : v0.1 Initial release
# 29-Dec-2026 : v0.2
#               - Bump dotlottie-rs version to 0.1.64
#               - Optimize dotlottie::rgba2png proc 
#               - Adds API documentation.

package require Tcl 8.6-
package require cffi 2.0
package require huddle
package require huddle::json
package require platform

namespace eval dotlottie {
    variable dirLib [file join [file dirname [info script]] [platform::generic] lib]
    variable version 0.2
    variable dlMinVersion "0.1.63"
    variable supportedDlVersions {0.1.63 0.1.64 0.1.65}

    if {[info exists ::env(DOTLOTTIE_LIB)]} {
        set libPath $::env(DOTLOTTIE_LIB)
        set dirLib [file dirname $::env(DOTLOTTIE_LIB)]
    } else { 
        switch -exact -- $::tcl_platform(os) {
            "Windows NT" {set lib dotlottie_player.dll}
            "Darwin"     {set lib libdotlottie_rs.dylib}
            default      {set lib libdotlottie_rs.so}
        }
        set libPath [file join $dirLib $lib]
    }

    if {![file exists $libPath]} {
        error "dotlottie(error): library not found: '$libPath'"
    }

    cffi::Wrapper create ::DL $libPath
}

package provide dotlottie $::dotlottie::version