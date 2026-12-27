# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.
# A binding for the C API of (https://github.com/LottieFiles/dotlottie-rs)

# 27-Dec-2026 : v0.1 Initial release

package require Tcl 8.6-
package require cffi 2.0
package require huddle
package require huddle::json
package require platform

namespace eval dotlottie {
    set dirLib [file join [file dirname [info script]] [platform::generic] lib]
    set version 0.1

    if {[info exists ::env(DOTLOTTIE_LIB)]} {
        set libPath $::env(DOTLOTTIE_LIB)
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