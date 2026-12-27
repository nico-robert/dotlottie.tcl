# 27-Dec-2026 : v1.0 : Initial example

lappend auto_path [file dirname [file normalize [info script]]]
source [file join [file dirname [info script]] _init_.tcl]

package require Tk
package require dotlottie

set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo 400 400]
$player load [file join $example::assets themed.lottie]

example::canvas .anim $photo
ttk::frame .themes
ttk::frame .slots
pack .anim
pack .themes .slots -padx 5 -pady 3

# "" restores the original colors.
set i 0
foreach {name id} {Default "" Water Water Air air Earth earth} {
    ttk::button .themes.b[incr i] -text $name -command [list $player theme $id]
    pack .themes.b$i -side left -padx 2
}

# One button per color slot, to pick its color.
proc pickColor {slot} {
    global player
    set color [tk_chooseColor -title $slot]
    if {$color eq ""} return
    # Color slots take values from 0.0 to 1.0.
    lassign [winfo rgb . $color] r g b
    $player colorSlot $slot [expr {$r / 65535.0}] \
        [expr {$g / 65535.0}] [expr {$b / 65535.0}]
}

set i 0
foreach slot [$player slotIds] {
    if {[$player slotType $slot] ne "color"} continue
    ttk::button .slots.b$i -text $slot -command [list pickColor $slot]
    grid .slots.b$i -row [expr {$i / 3}] -column [expr {$i % 3}] -sticky ew
    incr i
}

example::animate $player
