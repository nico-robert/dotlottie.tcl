# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

# Global
DL functions {
    {dotlottie_version ::dotlottie::dlVersion} DLRESULT {
        major {uint out} minor {uint out} patch {uint out} version {STR out}
    }
} -ignoremissing

if {[info commands "::dotlottie::dlVersion"] ne ""} {
    ::dotlottie::dlVersion major minor patch _version
    if {[package vcompare $_version $::dotlottie::dlMinVersion] < 0} {
        error "dotlottie version '$_version' is\
               unsupported. Need '$::dotlottie::dlMinVersion' or later."
    }

    set versions $::dotlottie::supportedDlVersions

    if {$_version ni $versions} {
        if {[package vcompare $_version [lindex $versions end]] == 1} {
            puts stderr "The dotlottie version '$_version' is higher than\
            those listed ([join $versions ", "]) as supported, some features\
            may not work or may be unstable."
        }
    }
}

DL function {dotlottie_set_threads ::dotlottie::set_threads} DLRESULT {threads uint}
DL function {dotlottie_load_font ::dotlottie::load_font} DLRESULT {name STR data binary size SIZE_T}
DL function {dotlottie_unload_font ::dotlottie::unload_font} DLRESULT {name STR}

# Player and loading
DL function {dotlottie_new_player ::dotlottie::new_player} PLAYER {}
DL function {dotlottie_destroy ::dotlottie::destroy} DLRESULT {p {PLAYER dispose}}
DL function {dotlottie_set_sw_target ::dotlottie::set_sw_target} DLRESULT {
    p PLAYER buffer pointer stride uint width uint height uint colorSpace {int {enum ::dotlottie::ColorSpace}}
}
DL function {dotlottie_load_animation_data ::dotlottie::load_animation_data} DLRESULT {p PLAYER json STR}
DL function {dotlottie_load_animation_path ::dotlottie::load_animation_path} DLRESULT {p PLAYER path STR}
DL function {dotlottie_load_animation ::dotlottie::load_animation} DLRESULT {p PLAYER id STR}
DL function {dotlottie_load_dotlottie_data ::dotlottie::load_data} DLRESULT {p PLAYER data binary size SIZE_T}

# Playback
foreach name {play pause stop render reset_theme clear_slots reset_slots} {
    DL function [list dotlottie_$name ::dotlottie::$name] DLRESULT {p PLAYER}
}
DL function {dotlottie_tick ::dotlottie::tick} DLRESULT {p PLAYER dt float rendered {uchar out}}
DL function {dotlottie_status ::dotlottie::status} {int {enum ::dotlottie::Status}} {p PLAYER}
DL function {dotlottie_is_complete ::dotlottie::is_complete} uchar {p PLAYER}

# Settings
DL function {dotlottie_set_mode ::dotlottie::set_mode} DLRESULT {p PLAYER mode {int {enum ::dotlottie::Mode}}}
DL function {dotlottie_get_mode ::dotlottie::get_mode} {int {enum ::dotlottie::Mode}} {p PLAYER}
DL function {dotlottie_set_speed ::dotlottie::set_speed} DLRESULT {p PLAYER speed float}
DL function {dotlottie_get_speed ::dotlottie::get_speed} float {p PLAYER}
DL function {dotlottie_set_loop ::dotlottie::set_loop} DLRESULT {p PLAYER loop uchar}
DL function {dotlottie_get_loop ::dotlottie::get_loop} uchar {p PLAYER}
DL function {dotlottie_set_loop_count ::dotlottie::set_loop_count} DLRESULT {p PLAYER count uint}
DL function {dotlottie_get_loop_count ::dotlottie::get_loop_count} uint {p PLAYER}
DL function {dotlottie_set_autoplay ::dotlottie::set_autoplay} DLRESULT {p PLAYER autoplay uchar}
DL function {dotlottie_get_autoplay ::dotlottie::get_autoplay} uchar {p PLAYER}
DL function {dotlottie_set_use_frame_interpolation ::dotlottie::set_use_frame_interpolation} DLRESULT {
    p PLAYER 
    enabled uchar
}
DL function {dotlottie_get_use_frame_interpolation ::dotlottie::get_use_frame_interpolation} uchar {p PLAYER}
DL function {dotlottie_set_background ::dotlottie::set_background} DLRESULT {p PLAYER r uchar g uchar b uchar a uchar}
DL function {dotlottie_get_background ::dotlottie::get_background} DLRESULT {
    p PLAYER r {uchar out} g {uchar out} b {uchar out} a {uchar out}
}
DL function {dotlottie_set_layout ::dotlottie::set_layout} DLRESULT {p PLAYER layout struct.::dotlottie::Layout}
DL function {dotlottie_get_layout ::dotlottie::get_layout} DLRESULT {p PLAYER layout {struct.::dotlottie::Layout out}}
DL function {dotlottie_set_audio_volume ::dotlottie::set_audio_volume} DLRESULT {p PLAYER volume float}
DL function {dotlottie_get_audio_volume ::dotlottie::get_audio_volume} DLRESULT {p PLAYER volume {float out}}

# Frames, segments and markers
DL function {dotlottie_set_frame ::dotlottie::set_frame} DLRESULT {p PLAYER frame float}
foreach name {total_frames duration current_frame} {
    DL function [list dotlottie_get_$name ::dotlottie::get_$name] DLRESULT {p PLAYER value {float out}}
}
DL function {dotlottie_get_current_loop_count ::dotlottie::get_current_loop_count} DLRESULT {p PLAYER value {uint out}}
DL function {dotlottie_get_animation_size ::dotlottie::get_animation_size} DLRESULT {
    p PLAYER 
    width {float out} 
    height {float out}
}
DL function {dotlottie_set_segment ::dotlottie::set_segment} DLRESULT {p PLAYER segment {pointer unsafe nullok}}
DL function {dotlottie_get_segment ::dotlottie::get_segment} DLRESULT {p PLAYER segment {float[2] out}}
DL function {dotlottie_set_marker ::dotlottie::set_marker} DLRESULT {p PLAYER marker {STR nullifempty}}
DL function {dotlottie_get_markers_count ::dotlottie::get_markers_count} DLRESULT {p PLAYER count {uint out}}
DL function {dotlottie_get_marker ::dotlottie::get_marker} DLRESULT {
    p PLAYER index uint name {STR out} start {float out} end {float out}
}

# Themes and slots
DL function {dotlottie_set_theme ::dotlottie::set_theme} DLRESULT {p PLAYER id STR}
DL function {dotlottie_set_theme_data ::dotlottie::set_theme_data} DLRESULT {p PLAYER data STR}
DL function {dotlottie_set_slots_str ::dotlottie::set_slots_str} DLRESULT {p PLAYER json STR}
DL function {dotlottie_set_slot_str ::dotlottie::set_slot_str} DLRESULT {p PLAYER id STR json STR}
DL function {dotlottie_clear_slot ::dotlottie::clear_slot} DLRESULT {p PLAYER id STR}
DL function {dotlottie_reset_slot ::dotlottie::reset_slot} DLRESULT {p PLAYER id STR}
DL function {dotlottie_set_color_slot ::dotlottie::set_color_slot} DLRESULT {p PLAYER id STR r float g float b float}
DL function {dotlottie_set_scalar_slot ::dotlottie::set_scalar_slot} DLRESULT {p PLAYER id STR value float}
DL function {dotlottie_set_text_slot ::dotlottie::set_text_slot} DLRESULT {p PLAYER id STR text STR}
DL function {dotlottie_set_vector_slot ::dotlottie::set_vector_slot} DLRESULT {p PLAYER id STR x float y float}
DL function {dotlottie_set_position_slot ::dotlottie::set_position_slot} DLRESULT {p PLAYER id STR x float y float}
DL function {dotlottie_set_image_slot_src ::dotlottie::set_image_slot_src} DLRESULT {p PLAYER id STR src STR}
DL function {dotlottie_get_slot_ids_count ::dotlottie::get_slot_ids_count} DLRESULT {p PLAYER count {uint out}}

# Strings are returned in a caller buffer: (buffer, capacity, size_out).
set _args {buffer {pointer unsafe nullok} capacity SIZE_T size {SIZE_T out}}
foreach name {get_manifest get_animation_id get_theme_id get_active_marker get_slots_str} {
    DL function [list dotlottie_$name ::dotlottie::$name] DLRESULT [list p PLAYER {*}$_args]
}
DL function {dotlottie_get_slot_id ::dotlottie::get_slot_id} DLRESULT [list p PLAYER index uint {*}$_args]
DL function {dotlottie_get_slot_type ::dotlottie::get_slot_type} DLRESULT [list p PLAYER id STR {*}$_args]
DL function {dotlottie_get_slot_str ::dotlottie::get_slot_str} DLRESULT [list p PLAYER id STR {*}$_args]
DL function {dotlottie_get_state_machine ::dotlottie::get_state_machine} DLRESULT [list p PLAYER id STR {*}$_args]
DL function {dotlottie_poll_event ::dotlottie::poll_event} int {p PLAYER event {struct.::dotlottie::Event out}}

# State machines
DL function {dotlottie_state_machine_load ::dotlottie::state_machine_load} {SM nullok} {p PLAYER id STR}
DL function {dotlottie_state_machine_load_data ::dotlottie::state_machine_load_data} {SM nullok} {p PLAYER json STR}
DL function {dotlottie_state_machine_release ::dotlottie::state_machine_release} void {sm {SM dispose}}
DL function {dotlottie_state_machine_start ::dotlottie::state_machine_start} DLRESULT {
    sm SM whitelist {STR nullifempty} requireUserInteraction uchar
}
DL function {dotlottie_state_machine_stop ::dotlottie::state_machine_stop} DLRESULT {sm SM}
DL function {dotlottie_state_machine_tick ::dotlottie::state_machine_tick} DLRESULT {sm SM dt float rendered {uchar out}}
foreach name {click pointer_down pointer_up pointer_move pointer_enter pointer_exit} {
    DL function [list dotlottie_state_machine_post_$name ::dotlottie::state_machine_post_$name] DLRESULT {
        sm SM x float y float
    }
}
DL function {dotlottie_state_machine_fire_event ::dotlottie::state_machine_fire_event} DLRESULT {sm SM event STR}
DL function {dotlottie_state_machine_set_seed ::dotlottie::state_machine_set_seed} DLRESULT {sm SM seed ulonglong}
DL function {dotlottie_state_machine_set_numeric_input ::dotlottie::state_machine_set_numeric_input} DLRESULT {
    sm SM key STR value float
}
DL function {dotlottie_state_machine_set_string_input ::dotlottie::state_machine_set_string_input} DLRESULT {
    sm SM key STR value STR
}
DL function {dotlottie_state_machine_set_boolean_input ::dotlottie::state_machine_set_boolean_input} DLRESULT {
    sm SM key STR value uchar
}
DL function {dotlottie_state_machine_get_numeric_input ::dotlottie::state_machine_get_numeric_input} DLRESULT {
    sm SM key STR value {float out}
}
DL function {dotlottie_state_machine_get_boolean_input ::dotlottie::state_machine_get_boolean_input} DLRESULT {
    sm SM key STR value {uchar out}
}
DL function {dotlottie_state_machine_get_string_input ::dotlottie::state_machine_get_string_input} DLRESULT [list \
    sm SM key STR {*}$_args \
]
DL function {dotlottie_state_machine_reset_input ::dotlottie::state_machine_reset_input} DLRESULT {sm SM key STR}
DL function {dotlottie_state_machine_get_inputs_count ::dotlottie::state_machine_get_inputs_count} DLRESULT {
    sm SM count {uint out}
}
DL function {dotlottie_state_machine_get_input_name ::dotlottie::state_machine_get_input_name} DLRESULT [list \
    sm SM index uint {*}$_args \
]
DL function {dotlottie_state_machine_get_input_type ::dotlottie::state_machine_get_input_type} DLRESULT [list \
    sm SM index uint {*}$_args \
]
DL function {dotlottie_state_machine_get_current_state ::dotlottie::state_machine_get_current_state} DLRESULT [list \
    sm SM {*}$_args \
]
DL function {dotlottie_state_machine_get_status ::dotlottie::state_machine_get_status} DLRESULT [list sm SM {*}$_args]
DL function {dotlottie_state_machine_poll_event ::dotlottie::state_machine_poll_event} int {
    sm SM event {struct.::dotlottie::SmEvent out}
}