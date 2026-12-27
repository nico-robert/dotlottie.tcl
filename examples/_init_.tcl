namespace eval example {
    variable dir    [file dirname [file normalize [info script]]]
    variable assets [file join $dir assets]
}

proc example::canvas {path photo} {
    label $path -image $photo -background white \
    -borderwidth 0 -padx 0 -pady 0 -highlightthickness 0
}

proc example::animate {player {script {}} {last ""}} {
    set now [clock microseconds]
    if {$last eq ""} {set last $now}
    $player tick [expr {($now - $last) / 1000.0}]
    uplevel #0 $script
    after 16 [list example::animate $player $script $now]
}
