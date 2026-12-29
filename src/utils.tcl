# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

namespace eval dotlottie {}

proc dotlottie::onError {info} {
    # Raised by cffi when a function does not return DOTLOTTIE_SUCCESS.
    #
    # info - Dictionary
    #
    # Returns: Nothing. Raises a Tcl error with errorCode {DOTLOTTIE name}.
    set result  [dict get $info Result]
    set name    [cffi::enum name ::dotlottie::Result $result $result]
    set command [dict get $info Command]

    return -code error -errorcode [list DOTLOTTIE $name] \
           "dotlottie(error): $name ($command)"
}

proc dotlottie::getString {function args} {
    # Calls a "(buffer, capacity, size_out)" function twice:
    # first to get the size, then the content.
    #
    # function - Name of the C function command
    # args     - Arguments placed before the buffer arguments
    #
    # Returns: The string returned by the function.
    $function {*}$args NULL 0 size_out
    set buffer [cffi::memory allocate $size_out]

    try {
        $function {*}$args $buffer $size_out size
        return [cffi::memory tostring $buffer utf-8]
    } finally {
        cffi::memory free $buffer
    }
}

proc dotlottie::getActive {function args} {
    # Same as getString, for values that may not be active.
    #
    # function - Name of the C function command
    # args     - Arguments placed before the buffer arguments
    #
    # Returns: The string returned by the function, or "" when
    #          nothing is active.
    try {
        return [getString $function {*}$args]
    } trap {DOTLOTTIE InvalidParameter} {} {
        return ""
    }
}

proc dotlottie::replaceText {json text} {
    # Replaces the string of every keyframe of a text document.
    #
    # json - Text slot value
    # text - New string
    #
    # Returns: The new JSON value.
    set document [huddle::json2huddle $json]
    set count [huddle llength [huddle get $document k]]

    for {set i 0} {$i < $count} {incr i} {
        huddle set document k $i s t [huddle string "@TEXT@"]
    }
    set value [huddle jsondump [huddle string $text] {} {}]

    return [string map \
        [list {"@TEXT@"} $value] \
        [huddle jsondump $document {} {}] \
    ]
}