# 27-Dec-2026 : v1.0 : Initial example

lappend auto_path [file dirname [file normalize [info script]]]
source [file join [file dirname [info script]] _init_.tcl]

package require Tk
package require dotlottie
package require huddle
package require huddle::json

set SIZE 240
set COLUMNS 4
set PIGEON_SPEED 0.5 ;# speed of the explosion, 0.1 in the file

# Dark gray, fine on a light or a dark web page.
# Light gray variant: "#d0d4da" "#e4e7eb" "#b4bac3" "#30363d"
set BACKGROUND "#161b22" ;# window
set TILE       "#2d333b" ;# tiles
set BORDER     "#444c56"
set FOREGROUND "#c9d1d9" ;# titles

wm title . "dotLottie"
. configure -background $BACKGROUND

proc tile {title file} {
    global SIZE COLUMNS TILE BORDER FOREGROUND players
    set n [llength $players]

    set photo [image create photo]
    set f [frame .t$n -background $TILE \
        -highlightthickness 1 -highlightbackground $BORDER]
    example::canvas $f.anim $photo
    $f.anim configure -background $TILE
    label $f.title -text $title -background $TILE -foreground $FOREGROUND
    pack $f.anim $f.title
    pack configure $f.title -pady 4
    grid $f -row [expr {$n / $COLUMNS}] -column [expr {$n % $COLUMNS}] \
        -padx 5 -pady 5

    set player [dotlottie::TkPlayer new $photo $SIZE $SIZE]
    $player load [file join $example::assets $file]
    lappend players $player

    return $player
}

proc startMachine {player file} {
    set f [open [file join $example::assets $file] r]
    try {set json [read $f]} finally {close $f}
    $player smLoadData $json
    $player smStart
}

proc every {ms script} {
    uplevel #0 $script
    after $ms [list every $ms $script]
}

set players {}

set emojis [tile "Animations" emojis.lottie]
set manifest [huddle get_stripped [huddle::json2huddle [$emojis manifest]]]
set ids [lmap animation [dict get $manifest animations] {dict get $animation id}]
set emoji 0
every 2500 {
    $emojis loadAnimation [lindex $ids $emoji]
    set emoji [expr {($emoji + 1) % [llength $ids]}]
}

set themed [tile "Themes" themed_transparent.lottie]
set theme 0
every 1500 {
    $themed theme [lindex {"" Water air earth} $theme]
    set theme [expr {($theme + 1) % 4}]
}

set clock [tile "Text slot" text.json]
set style [huddle::json2huddle [$clock slot my_text]]
huddle set style k 0 s s [huddle number 110]
$clock slot my_text [huddle jsondump $style {} {}]
every 250 {
    $clock textSlot my_text [clock format [clock seconds] -format %H:%M:%S]
}

set pigeon [tile "Explosion" sm_exploding_pigeon.lottie]
$pigeon smLoad "Exploding Pigeon"
set machine [huddle::json2huddle [$pigeon smDefinition "Exploding Pigeon"]]
huddle set machine states 1 speed [huddle number $PIGEON_SPEED]
$pigeon smLoadData [huddle jsondump $machine {} {}]
$pigeon smStart
# The explosion starts 2 s after the pigeon starts running.
set running 0
every 250 {
    set running [expr {[$pigeon state] eq "Pigeon Running" ? $running + 250 : 0}]
    if {$running >= 2000} {$pigeon fire Explode}
}

set stars [tile "Star rating" star_rating.lottie]
startMachine $stars sm_rating.json
set rating 0
every 1200 {
    set rating [expr {$rating % 5 + 1}]
    $stars input numeric rating $rating
}

set smileys [tile "Tweened states" smiley-slider.lottie]
startMachine $smileys sm_smileys.json
set mood 0
every 2500 {
    set mood [expr {$mood % 5 + 1}]
    $smileys input numeric rating $mood
}

startMachine [tile "Traffic lights" traffic_lights.lottie] sm_traffic_lights.json

set toggle [tile "Toggle" toggle.json]
startMachine $toggle sm_toggle.json
every 1500 {
    $toggle post pointer_down 1 1
}

set last [clock microseconds]
proc loop {} {
    global players last
    set now [clock microseconds]
    set dt [expr {($now - $last) / 1000.0}]
    set last $now

    foreach player $players {
        $player tick $dt
        $player events
        $player smEvents
    }
    after 16 loop
}
loop
