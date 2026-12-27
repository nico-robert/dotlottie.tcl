# 27-Dec-2026 : v1.0 : Initial example

lappend auto_path [file dirname [file normalize [info script]]]
source [file join [file dirname [info script]] _init_.tcl]

package require Tk
package require dotlottie

set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo 400 400]
$player load [file join $example::assets sm_exploding_pigeon.lottie]
$player smLoad "Exploding Pigeon"
set machine [huddle::json2huddle [$player smDefinition "Exploding Pigeon"]]
huddle set machine states 1 speed [huddle number 0.5]
$player smLoadData [huddle jsondump $machine {} {}]
$player smStart
$player smStart

example::canvas .anim $photo
ttk::label .state -anchor w
pack .anim
pack .state -fill x -padx 5 -pady 3

# Forward the mouse to the state machine.
bind .anim <Enter>           {$player post pointer_enter %x %y}
bind .anim <Leave>           {$player post pointer_exit %x %y}
bind .anim <Motion>          {$player post pointer_move %x %y}
bind .anim <ButtonPress-1>   {$player post pointer_down %x %y}
bind .anim <ButtonRelease-1> {
    $player post pointer_up %x %y
    $player post click %x %y
}

proc report {} {
    global player
    foreach event [$player smEvents] {
        if {[lindex $event 0] eq "StateMachineTransition"} {
            puts "transition: [lindex $event 1] -> [lindex $event 2]"
        }
    }
    $player events ;# drain the player queue
    .state configure -text "State: [$player state]"
}

example::animate $player report
