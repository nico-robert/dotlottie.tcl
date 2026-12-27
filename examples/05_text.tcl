# 27-Dec-2026 : v1.0 : Initial example

lappend auto_path [file dirname [file normalize [info script]]]
source [file join [file dirname [info script]] _init_.tcl]

package require Tk
package require dotlottie

set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo 400 400]
$player load [file join $example::assets text.json]

# The animation declares one text slot: "my_text".
set slot my_text

set text  "Tcl/Tk"
set size  90
set color red
set clockOn 0

proc setStyle {key value} {
    global player slot text
    set document [huddle::json2huddle [$player slot $slot]]
    huddle set document k 0 s $key $value
    huddle set document k 0 s t [huddle string ""]
    $player slot $slot [huddle jsondump $document {} {}]
    $player textSlot $slot $text
}

proc setSize {value} {
    setStyle s [huddle number [expr {round($value)}]]
}

proc setColor {name} {
    # RGB components from 0 to 1.
    lassign [winfo rgb . $name] r g b
    setStyle fc [huddle list \
        [huddle number [expr {$r / 65535.0}]] \
        [huddle number [expr {$g / 65535.0}]] \
        [huddle number [expr {$b / 65535.0}]] \
        [huddle number 1]]
}

proc setText {args} {
    global player slot text
    $player textSlot $slot $text
}

proc showClock {} {
    global text clockOn
    if {!$clockOn} {return}
    set text [clock format [clock seconds] -format %H:%M:%S]
    after 200 showClock
}

proc toggleClock {} {
    global clockOn text
    if {$clockOn} {
        .bar.entry state disabled
        showClock
    } else {
        after cancel showClock
        .bar.entry state !disabled
        set text "Tcl/Tk"
    }
}

example::canvas .anim $photo
ttk::frame .bar
ttk::entry .bar.entry -textvariable text
ttk::checkbutton .bar.clock -text "Clock" -variable clockOn \
    -command toggleClock
ttk::combobox .bar.color -state readonly -width 8 \
    -values {red orange green blue purple black} -textvariable color
ttk::frame .size
ttk::label .size.label -text "Size"
ttk::scale .size.scale -from 30 -to 200 -value $size -command setSize

pack .anim
pack .bar -fill x -padx 5 -pady 5
pack .bar.entry -side left -fill x -expand 1
pack .bar.clock .bar.color -side left -padx 2
pack .size -fill x -padx 5 -pady {0 5}
pack .size.label -side left -padx 2
pack .size.scale -side left -fill x -expand 1

bind .bar.color <<ComboboxSelected>> {setColor $color}
trace add variable text write setText

setSize $size
setColor $color

example::animate $player
