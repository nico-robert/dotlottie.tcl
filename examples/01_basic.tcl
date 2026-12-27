# 27-Dec-2026 : v1.0 : Initial example

lappend auto_path [file dirname [file normalize [info script]]]
source [file join [file dirname [info script]] _init_.tcl]

package require Tk
package require dotlottie

set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo 300 300]
$player load [file join $example::assets bouncy_ball.json]

example::canvas .anim $photo
pack .anim

example::animate $player