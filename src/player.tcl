# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

namespace eval dotlottie {}

oo::class create dotlottie::Player {
    variable _player
    variable _sm
    variable _buffer
    variable _size
    variable _width
    variable _height
    variable _dirty
    variable _colorSpace

    constructor {width height {colorSpace "ABGR8888S"}} {
        # Creates a player and its rendering buffer. Looping is enabled.
        #
        # width      - Frame width in pixels
        # height     - Frame height in pixels
        # colorSpace - ABGR8888, ABGR8888S, ARGB8888 or ARGB8888S
        #
        # Returns: A new dotlottie::Player object.
        set _sm ""
        set _buffer ""
        set _colorSpace [my Enum ColorSpace $colorSpace]
        set _player [dotlottie::new_player]
        my resize $width $height

        dotlottie::set_loop $_player 1
    }

    destructor {
        # Releases the state machine, the player and the rendering buffer.
        #
        # Returns: Nothing.
        my smRelease ;# the state machine borrows the player
        dotlottie::destroy $_player

        if {$_buffer ne ""} {
            cffi::memory free $_buffer
        }

        return {}
    }

    method S {function args} {
        # Calls a state machine function returning a string.
        #
        # function - Function name
        # args     - Arguments placed before the buffer arguments
        #
        # Returns: The string returned by the function.
        return [dotlottie::getString \
            dotlottie::state_machine_$function \
            [my Sm] {*}$args \
        ]
    }

    method Sm {} {
        # Gets the state machine handle. Raises an error if none is loaded.
        #
        # Returns: The state machine pointer.
        if {$_sm eq ""} {
            error "dotlottie(error): no state machine loaded"
        }

        return $_sm
    }

    method Enum {enum name} {
        # Checks a name against a cffi enum.
        #
        # enum - Enum name, e.g. Mode
        # name - Member name
        #
        # Returns: The member name.
        set members [cffi::enum members ::dotlottie::$enum]

        if {![dict exists $members $name]} {
            error "dotlottie(error): '$name' is not one of: [dict keys $members]"
        }

        return $name
    }

    method EnumName {enum value} {
        # Converts an enum value back to its name.
        #
        # enum  - Enum name
        # value - Integer value
        #
        # Returns: The member name, or the value itself if unknown.
        return [cffi::enum name ::dotlottie::$enum $value $value]
    }

    method resize {width height} {
        # Allocates a new rendering buffer.
        #
        # width  - Frame width in pixels
        # height - Frame height in pixels
        #
        # Returns: Nothing.
        if {
            ($_buffer ne "") && 
            ($width == $_width) && 
            ($height == $_height)
        } {
            return {}
        }
        set size [expr {$width * $height * 4}]
        set buffer [cffi::memory allocate $size]
        cffi::memory fill $buffer 0 $size
        dotlottie::set_sw_target $_player \
        $buffer $width $width $height $_colorSpace

        if {$_buffer ne ""} {
            cffi::memory free $_buffer
        }

        lassign [list \
            $buffer $size $width $height \
        ] _buffer _size _width _height
        set _dirty 1

        return {}
    }

    # --- Loading ---
    method load {file} {
        # Loads a .lottie or .json file and starts playing it.
        # Releases the current state machine.
        #
        # file - Path of the animation file
        #
        # Returns: Nothing.
        my smRelease
        if {[string tolower [file extension $file]] eq ".lottie"} {
            set f [open $file rb]
            try {set data [read $f]} finally {close $f}
            dotlottie::load_data $_player $data [string length $data]
        } else {
            dotlottie::load_animation_path $_player [file normalize $file]
        }
        my play
        set _dirty 1

        return {}
    }

    method loadData {json} {
        # Loads an animation from a JSON string and starts playing it.
        # Releases the current state machine.
        #
        # json - Lottie JSON data
        #
        # Returns: Nothing.
        my smRelease
        dotlottie::load_animation_data $_player $json
        my play
        set _dirty 1

        return {}
    }

    method loadAnimation {id} {
        # Switches to another animation of the loaded .lottie file.
        # Releases the current state machine.
        #
        # id - Animation id, as listed in the manifest
        #
        # Returns: Nothing.
        my smRelease
        dotlottie::load_animation $_player $id
        my play
        set _dirty 1

        return {}
    }

    method manifest {} {
        # Gets the manifest of the loaded .lottie file.
        #
        # Returns: A JSON string.
        return [dotlottie::getString dotlottie::get_manifest $_player]
    }

    method animationId {} {
        # Gets the id of the current animation.
        #
        # Returns: A string.
        return [dotlottie::getString dotlottie::get_animation_id $_player]
    }

    # --- Playback ---
    method play {} {
        # Starts or resumes playback. Does nothing if already playing.
        #
        # Returns: Nothing.
        if {[my status] ne "Playing"} {
            dotlottie::play $_player
        }

        return {}
    }

    method pause {} {
        # Pauses playback.
        #
        # Returns: Nothing.
        dotlottie::pause $_player

        return {}
    }

    method stop {} {
        # Stops playback.
        #
        # Returns: Nothing.
        dotlottie::stop $_player
        set _dirty 1

        return {}
    }

    method status {} {
        # Gets the playback status.
        #
        # Returns: Idle, Playing, Paused, Stopped or Tweening.
        return [my EnumName Status [dotlottie::status $_player]]
    }

    method isComplete {} {
        # Tells whether the animation has completed playback.
        #
        # Returns: 1 if complete, 0 otherwise.
        return [dotlottie::is_complete $_player]
    }

    # --- Settings: without argument, return the current value ---
    method speed {args} {
        # Sets and/or gets the playback speed.
        #
        # args - Optional double value (1.0 is normal speed)
        #
        # Returns: The current speed.
        if {[llength $args]} {
            dotlottie::set_speed $_player [lindex $args 0]
        }

        return [dotlottie::get_speed $_player]
    }

    method mode {args} {
        # Sets and/or gets the playback mode.
        #
        # args - Optional mode: Forward, Reverse, Bounce or ReverseBounce
        #
        # Returns: The current mode.
        if {[llength $args]} {
            dotlottie::set_mode $_player [my Enum Mode [lindex $args 0]]
        }

        return [my EnumName Mode [dotlottie::get_mode $_player]]
    }

    method loop {args} {
        # Enables or disables looping, or gets its state.
        #
        # args - Optional boolean value
        #
        # Returns: 1 if looping, 0 otherwise.
        if {[llength $args]} {
            dotlottie::set_loop $_player [expr {!![lindex $args 0]}]
        }

        return [dotlottie::get_loop $_player]
    }

    method loopCount {args} {
        # Sets and/or gets the number of loops.
        #
        # args - Optional integer value (0 means unlimited)
        #
        # Returns: The current loop count.
        if {[llength $args]} {
            dotlottie::set_loop_count $_player [lindex $args 0]
        }

        return [dotlottie::get_loop_count $_player]
    }

    method autoplay {args} {
        # Sets and/or gets the autoplay flag.
        #
        # args - Optional boolean value
        #
        # Returns: 1 if autoplay is enabled, 0 otherwise.
        if {[llength $args]} {
            dotlottie::set_autoplay $_player [expr {!![lindex $args 0]}]
        }

        return [dotlottie::get_autoplay $_player]
    }

    method interpolation {args} {
        # Sets and/or gets frame interpolation.
        #
        # args - Optional boolean value
        #
        # Returns: 1 if interpolation is enabled, 0 otherwise.
        if {[llength $args]} {
            dotlottie::set_use_frame_interpolation $_player [expr {!![lindex $args 0]}]
        }

        return [dotlottie::get_use_frame_interpolation $_player]
    }

    method volume {args} {
        # Sets and/or gets the audio volume.
        # Requires a library built with audio support.
        #
        # args - Optional double value between 0.0 and 1.0
        #
        # Returns: The current volume.
        if {[llength $args]} {
            dotlottie::set_audio_volume $_player [lindex $args 0]
        }

        dotlottie::get_audio_volume $_player v

        return $v
    }

    method background {args} {
        # Sets and/or gets the background color.
        #
        # args - Optional {r g b ?a?}, integers from 0 to 255 (a: 255 by default)
        #
        # Returns: A list {r g b a}.
        if {[llength $args]} {
            lassign $args r g b a
            dotlottie::set_background $_player $r $g $b [expr {$a eq "" ? 255 : $a}]
            set _dirty 1
        }
        dotlottie::get_background $_player r g b a

        return [list $r $g $b $a]
    }

    method layout {args} {
        # Sets and/or gets how the animation fits in the frame.
        #
        # args - Optional {fit ?alignX? ?alignY?}
        #        fit: Contain, Fill, Cover, FitWidth, FitHeight or None
        #        alignX, alignY: double values from 0.0 to 1.0 (0.5 by default)
        #
        # Returns: A list {fit alignX alignY}.
        if {[llength $args]} {
            lassign $args fit ax ay
            if {$ax eq ""} {set ax 0.5}
            if {$ay eq ""} {set ay 0.5}
            dotlottie::set_layout $_player [dict create fit [my Enum Fit $fit] alignX $ax alignY $ay]
            set _dirty 1
        }
        dotlottie::get_layout $_player l

        return [list \
            [my EnumName Fit [dict get $l fit]] \
            [dict get $l alignX] \
            [dict get $l alignY] \
        ]
    }

    # --- Frames, segments and markers ---
    method frame {args} {
        # Sets and/or gets the current frame.
        #
        # args - Optional frame number (double value)
        #
        # Returns: The current frame number.
        if {[llength $args]} {
            dotlottie::set_frame $_player [lindex $args 0]
            set _dirty 1
        }
        dotlottie::get_current_frame $_player v

        return $v
    }

    method totalFrames {} {
        # Gets the number of frames.
        #
        # Returns: A double value.
        dotlottie::get_total_frames $_player v

        return $v
    }

    method duration {} {
        # Gets the duration of the animation.
        #
        # Returns: A double value, in milliseconds.
        dotlottie::get_duration $_player v

        return $v
    }

    method currentLoop {} {
        # Gets the number of completed loops.
        #
        # Returns: An integer.
        dotlottie::get_current_loop_count $_player v

        return $v
    }

    method animationSize {} {
        # Gets the native size of the animation.
        #
        # Returns: A list {width height}.
        dotlottie::get_animation_size $_player w h

        return [list $w $h]
    }

    method segment {args} {
        # Sets, clears or gets the played frame range.
        #
        # args - {start end} sets the segment, {} clears it,
        #        no argument returns it
        #
        # Returns: A list {start end} without argument, otherwise nothing.
        if {[llength $args] == 1 && [lindex $args 0] eq ""} {
            dotlottie::set_segment $_player NULL
        } elseif {[llength $args] == 2} {
            set mem [cffi::memory frombinary [binary format r2 $args]]
            try {
                dotlottie::set_segment $_player $mem
            } finally {
                cffi::memory free $mem
            }
        } else {
            dotlottie::get_segment $_player s
            return $s
        }

        return {}
    }

    method markers {} {
        # Gets the markers of the animation.
        #
        # Returns: A list of {name start end}.
        dotlottie::get_markers_count $_player count
        set result {}
        for {set i 0} {$i < $count} {incr i} {
            dotlottie::get_marker $_player $i name start end
            lappend result [list $name $start $end]
        }

        return $result
    }

    method marker {args} {
        # Sets and/or gets the active marker.
        #
        # args - Optional marker name, "" clears it
        #
        # Returns: The active marker name, or "" if none.
        if {[llength $args]} {
            dotlottie::set_marker $_player [lindex $args 0]
        }

        return [dotlottie::getActive dotlottie::get_active_marker $_player]
    }

    # --- Themes ---
    method theme {args} {
        # Sets, resets and/or gets the active theme.
        #
        # args - Optional theme id, "" restores the default colors
        #
        # Returns: The active theme id, or "" if none.
        if {[llength $args]} {
            set id [lindex $args 0]
            if {$id eq ""} {
                dotlottie::reset_theme $_player
            } else {
                dotlottie::set_theme $_player $id
            }
            set _dirty 1
        }

        return [dotlottie::getActive dotlottie::get_theme_id $_player]
    }

    method themeData {json} {
        # Applies a theme given as data.
        #
        # json - Theme JSON data
        #
        # Returns: Nothing.
        dotlottie::set_theme_data $_player $json
        set _dirty 1

        return {}
    }

    # --- Slots ---
    method slotIds {} {
        # Gets the slot ids of the animation.
        #
        # Returns: A list of ids.
        dotlottie::get_slot_ids_count $_player count
        set result {}
        for {set i 0} {$i < $count} {incr i} {
            lappend result [dotlottie::getString dotlottie::get_slot_id $_player $i]
        }

        return $result
    }

    method slotType {id} {
        # Gets the type of a slot.
        #
        # id - Slot id
        #
        # Returns: The slot type name.
        return [dotlottie::getString dotlottie::get_slot_type $_player $id]
    }

    method slot {id args} {
        # Sets and/or gets the value of a slot.
        #
        # id   - Slot id
        # args - Optional JSON value
        #
        # Returns: The slot value as a JSON string.
        if {[llength $args]} {
            dotlottie::set_slot_str $_player $id [lindex $args 0]
            set _dirty 1
        }

        return [dotlottie::getString dotlottie::get_slot_str $_player $id]
    }

    method slots {args} {
        # Sets and/or gets all slots.
        #
        # args - Optional JSON object, keyed by slot id
        #
        # Returns: A JSON string.
        if {[llength $args]} {
            dotlottie::set_slots_str $_player [lindex $args 0]
            set _dirty 1
        }

        return [dotlottie::getString dotlottie::get_slots_str $_player]
    }

    method colorSlot {id r g b} {
        # Sets a color slot.
        #
        # id - Slot id
        # r  - Red, from 0.0 to 1.0
        # g  - Green, from 0.0 to 1.0
        # b  - Blue, from 0.0 to 1.0
        #
        # Returns: Nothing.
        dotlottie::set_color_slot $_player $id $r $g $b
        set _dirty 1

        return {}
    }

    method scalarSlot {id value} {
        # Sets a scalar slot.
        #
        # id    - Slot id
        # value - Double value
        #
        # Returns: Nothing.
        dotlottie::set_scalar_slot $_player $id $value
        set _dirty 1

        return {}
    }

    method textSlot {id text} {
        # Changes the string of a text slot, keeping its font, size and color.
        #
        # id   - Slot id
        # text - Text string
        #
        # Returns: Nothing.
        if {[my slotType $id] ne "text"} {
            error "dotlottie(error): '$id' is not a text slot"
        }
        set json [dotlottie::getString dotlottie::get_slot_str $_player $id]
        set replace [dotlottie::replaceText $json $text]
        dotlottie::set_slot_str $_player $id $replace
        set _dirty 1

        return {}
    }

    method vectorSlot {id x y} {
        # Sets a 2D vector slot.
        #
        # id - Slot id
        # x  - Double value
        # y  - Double value
        #
        # Returns: Nothing.
        dotlottie::set_vector_slot $_player $id $x $y
        set _dirty 1

        return {}
    }

    method positionSlot {id x y} {
        # Sets a 2D position slot.
        #
        # id - Slot id
        # x  - Double value
        # y  - Double value
        #
        # Returns: Nothing.
        dotlottie::set_position_slot $_player $id $x $y
        set _dirty 1

        return {}
    }

    method imageSlot {id src} {
        # Sets the source of an image slot.
        #
        # id  - Slot id
        # src - data: URI, http(s) URL or image name in the package
        #
        # Returns: Nothing.
        dotlottie::set_image_slot_src $_player $id $src
        set _dirty 1

        return {}
    }

    method clearSlot {id} {
        # Clears a slot.
        #
        # id - Slot id
        #
        # Returns: Nothing.
        dotlottie::clear_slot $_player $id
        set _dirty 1

        return {}
    }

    method clearSlots {} {
        # Clears all slots.
        #
        # Returns: Nothing.
        dotlottie::clear_slots $_player
        set _dirty 1

        return {}
    }

    method resetSlot {id} {
        # Restores the default value of a slot.
        #
        # id - Slot id
        #
        # Returns: Nothing.
        dotlottie::reset_slot $_player $id
        set _dirty 1

        return {}
    }

    method resetSlots {} {
        # Restores the default value of all slots.
        #
        # Returns: Nothing.
        dotlottie::reset_slots $_player
        set _dirty 1

        return {}
    }

    # --- State machine ---
    method smLoad {id} {
        # Loads a state machine of the loaded .lottie file.
        #
        # id - State machine id
        #
        # Returns: Nothing.
        my smRelease
        set sm [dotlottie::state_machine_load $_player $id]
        my SmAttach $sm

        return {}
    }

    method smLoadData {json} {
        # Loads a state machine from a JSON definition.
        #
        # json - State machine JSON data
        #
        # Returns: Nothing.
        my smRelease
        set sm [dotlottie::state_machine_load_data $_player $json]
        my SmAttach $sm

        return {}
    }

    method SmAttach {sm} {
        # Stores a loaded state machine. Raises an error if loading failed.
        #
        # sm - State machine pointer, possibly NULL
        #
        # Returns: Nothing.
        if {[cffi::pointer isnull $sm]} {
            error "dotlottie(error): unable to load the state machine"
        }
        set _sm $sm

        return {}
    }

    method smLoaded {} {
        # Tells whether a state machine is loaded.
        #
        # Returns: 1 if loaded, 0 otherwise.
        return [expr {$_sm ne ""}]
    }

    method smDefinition {id} {
        # Gets the definition of a state machine.
        #
        # id - State machine id
        #
        # Returns: A JSON string.
        return [dotlottie::getString dotlottie::get_state_machine $_player $id]
    }

    method smStart {{whitelist ""} {requireUserInteraction 1}} {
        # Starts the loaded state machine.
        #
        # whitelist              - Comma-separated list of allowed URL patterns
        # requireUserInteraction - Boolean, require a user action before opening URLs
        #
        # Returns: Nothing.
        dotlottie::state_machine_start [my Sm] $whitelist $requireUserInteraction

        return {}
    }

    method smStop {} {
        # Stops the loaded state machine.
        #
        # Returns: Nothing.
        dotlottie::state_machine_stop [my Sm]

        return {}
    }

    method smRelease {} {
        # Releases the state machine, if any.
        #
        # Returns: Nothing.
        if {[info exists _sm] && $_sm ne ""} {
            dotlottie::state_machine_release $_sm
            set _sm ""
        }

        return {}
    }

    method post {type x y} {
        # Sends a pointer event to the state machine, if one is loaded.
        #
        # type - click, pointer_down, pointer_up, pointer_move,
        #        pointer_enter or pointer_exit
        # x    - X coordinate in frame pixels
        # y    - Y coordinate in frame pixels
        #
        # Returns: Nothing.
        if {$_sm ne ""} {
            dotlottie::state_machine_post_$type $_sm $x $y
        }

        return {}
    }

    method fire {event} {
        # Fires an event input of the state machine.
        #
        # event - Event input name
        #
        # Returns: Nothing.
        dotlottie::state_machine_fire_event [my Sm] $event

        return {}
    }

    method seed {seed} {
        # Seeds the random generator of the state machine.
        #
        # seed - Unsigned integer value
        #
        # Returns: Nothing.
        dotlottie::state_machine_set_seed [my Sm] $seed

        return {}
    }

    method state {} {
        # Gets the current state of the state machine.
        #
        # Returns: The state name.
        return [my S get_current_state]
    }

    method smStatus {} {
        # Gets the status of the state machine.
        #
        # Returns: A string.
        return [my S get_status]
    }

    method inputs {} {
        # Gets the inputs of the state machine.
        #
        # Returns: A list of {name type}.
        dotlottie::state_machine_get_inputs_count [my Sm] count
        set result {}
        for {set i 0} {$i < $count} {incr i} {
            lappend result [list [my S get_input_name $i] [my S get_input_type $i]]
        }

        return $result
    }

    method input {type key args} {
        # Sets and/or gets an input of the state machine.
        #
        # type - numeric, boolean or string
        # key  - Input name
        # args - Optional new value
        #
        # Returns: The current value of the input.
        switch -exact -- $type {
            numeric - boolean {
                if {[llength $args]} {
                    dotlottie::state_machine_set_${type}_input [my Sm] $key [lindex $args 0]
                }
                dotlottie::state_machine_get_${type}_input [my Sm] $key v

                return $v
            }
            string {
                if {[llength $args]} {
                    dotlottie::state_machine_set_string_input [my Sm] $key [lindex $args 0]
                }
                return [my S get_string_input $key]
            }
            default {
                error "dotlottie(error): type should be numeric, boolean or string"
            }
        }
    }

    method resetInput {key} {
        # Restores the initial value of an input.
        #
        # key - Input name
        #
        # Returns: Nothing.
        dotlottie::state_machine_reset_input [my Sm] $key

        return {}
    }

    # --- Events ---
    method events {} {
        # Drains the player event queue.
        #
        # Returns: A list of {type value}. value is a frame number for
        #          Frame and Render, a loop number for Loop and Complete,
        #          and empty otherwise.
        set result {}
        while {[dotlottie::poll_event $_player e] == 1} {
            set type [my EnumName PlayerEvent [dict get $e type]]
            set value [dict get $e data]
            if {$type in {Frame Render}} {
                binary scan [binary format n $value] f value
            } elseif {$type ni {Loop Complete}} {
                set value ""
            }
            lappend result [list $type $value]
        }

        return $result
    }

    method smEvents {} {
        # Drains the state machine event queue.
        #
        # Returns: A list of events {type ?data ...?}, empty if no state
        #          machine is loaded.
        set result {}
        if {$_sm eq ""} {
            return $result
        }
        while {[dotlottie::state_machine_poll_event $_sm e] == 1} {
            dict with e {}
            set name [my EnumName StateMachineEvent $type]
            switch -exact -- $name {
                StateMachineStart - StateMachineStop {
                    set data {}
                }
                StateMachineTransition {
                    set data [list [my Cstr $a] [my Cstr $b]]
                }
                StateMachineStringInputChange {
                    set data [list [my Cstr $a] [my Cstr $b] [my Cstr $c]]
                }
                StateMachineNumericInputChange {
                    # Two floats following the name pointer.
                    if {$::tcl_platform(pointerSize) == 8} {
                        binary scan [binary format m $b] f2 values
                    } else {
                        binary scan [binary format n2 [list $b $c]] f2 values
                    }
                    set data [list [my Cstr $a] {*}$values]
                }
                StateMachineBooleanInputChange {
                    set data [list [my Cstr $a] [expr {$b & 1}] [expr {($b >> 8) & 1}]]
                }
                default {
                    set data [list [my Cstr $a]]
                }
            }
            lappend result [list $name {*}$data]
        }

        return $result
    }

    method Cstr {address} {
        # Reads a C string from an address.
        #
        # address - Integer address, 0 for NULL
        #
        # Returns: The string, or "" if the address is 0.
        if {$address == 0} {
            return ""
        }

        return [cffi::memory tostring! [cffi::pointer make $address] utf-8]
    }

    # --- Rendering ---
    method size {} {
        # Gets the size of the rendering buffer.
        #
        # Returns: A list {width height}.
        return [list $_width $_height]
    }

    method data {} {
        # Gets the current frame as raw bytes.
        #
        # Returns: A byte array of width * height * 4 bytes.
        return [cffi::memory tobinary $_buffer $_size]
    }

    method colorSpace {} {
        # Gets the color space of the rendering buffer.
        #
        # Returns: The color space name.
        return $_colorSpace
    }

    method tick {dt} {
        # Advances the animation, or the state machine if one is loaded,
        # and renders the new frame.
        #
        # dt - Elapsed time in milliseconds
        #
        # Returns: 1 if the frame changed, 0 otherwise.
        if {$_sm ne ""} {
            dotlottie::state_machine_tick $_sm $dt rendered
        } else {
            dotlottie::tick $_player $dt rendered
        }
        set changed [expr {$rendered || $_dirty}]
        if {$changed} {
            if {!$rendered} {
                # "render" fails when there is nothing new to draw.
                try {dotlottie::render $_player} trap {DOTLOTTIE Error} {} {}
            }
            set _dirty 0
        }

        return $changed
    }
}