# 27-Dec-2026 : v1.0 : Initial example

lappend auto_path [file dirname [file normalize [info script]]]
source [file join [file dirname [info script]] _init_.tcl]

package require Tk
package require dotlottie

set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo 300 300]
$player load [file join $example::assets emojis.lottie]

# Animation ids listed in the manifest.
set ids {}
set manifest [huddle get_stripped [huddle::json2huddle [$player manifest]]]
foreach animation [dict get $manifest animations] {
    lappend ids [dict get $animation id]
}

example::canvas .anim $photo
ttk::frame .bar
ttk::combobox .bar.id -values $ids -state readonly -width 18
ttk::button .bar.play -text "Pause" -width 8 -command togglePlay
ttk::label .bar.label -text "Speed"
ttk::scale .bar.speed -from 0.25 -to 3.0 -value 1.0 \
-command {apply {{v} {$::player speed $v}}}
ttk::scale .pos -from 0 -to 1 -command seek

pack .anim
pack .pos -fill x -padx 5
pack .bar -fill x -padx 5 -pady 5
pack .bar.id .bar.play .bar.label -side left -padx 2
pack .bar.speed -side left -fill x -expand 1

proc togglePlay {} {
    global player
    if {[$player status] eq "Playing"} {
        $player pause
        .bar.play configure -text "Play"
    } else {
        $player play
        .bar.play configure -text "Pause"
    }
}

proc seek {value} {
    global player
    # Setting the current frame again is an error.
    if {abs($value - [$player frame]) < 0.5} return
    $player frame $value
}

proc showAnimation {id} {
    global player
    $player loadAnimation $id
    .pos configure -to [expr {[$player totalFrames] - 1}]
    .bar.play configure -text "Pause"
}

bind .bar.id <<ComboboxSelected>> {showAnimation [.bar.id get]}
.bar.id set [lindex $ids 0]
showAnimation [lindex $ids 0]

# Move the slider along with the animation.
example::animate $player {.pos set [$player frame]}