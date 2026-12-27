# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

package ifneeded dotlottie 0.1 [list apply {dir {
    source [file join $dir dotlottie.tcl]
    source [file join src utils.tcl]
    source [file join src alias.tcl]
    source [file join src enum.tcl]
    source [file join src struct.tcl]
    source [file join src funcs.tcl]
    source [file join src player.tcl]
    source [file join src tk_player.tcl]
}} $dir]