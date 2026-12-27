# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

namespace eval dotlottie {}

proc dotlottie::rgba2png {bytes width height} {
    # Wraps straight RGBA bytes in a PNG.
    #
    # bytes  - Byte array of width * height * 4 bytes
    # width  - Image width
    # height - Image height
    #
    # Returns: A byte array containing the PNG data.
    set stride [expr {$width * 4}]
    set raw ""
    for {set y 0} {$y < $height} {incr y} {
        set off [expr {$y * $stride}]
        append raw \x00 [string range $bytes $off [expr {$off + $stride - 1}]]
    }
    set png [binary format H* 89504e470d0a1a0a]
    foreach {type data} [list \
        IHDR [binary format IIccccc $width $height 8 6 0 0 0] \
        IDAT [zlib compress $raw 1] \
        IEND ""] {
        append png [binary format I [string length $data]] $type $data \
            [binary format I [zlib crc32 $type$data]]
    }

    return $png
}

oo::class create dotlottie::TkPlayer {
    superclass dotlottie::Player
    variable _photo

    constructor {photo width height} {
        # Creates a player drawing into a Tk photo image.
        #
        # photo  - Tk photo image receiving the frames
        # width  - Frame width in pixels
        # height - Frame height in pixels
        #
        # Returns: A new dotlottie::TkPlayer object.
        set _photo $photo ;# needed by "resize", called by the parent
        next $width $height "ABGR8888S" ;# the PNG layout
    }

    method resize {width height} {
        # Allocates a new rendering buffer and resizes the photo.
        #
        # width  - Frame width in pixels
        # height - Frame height in pixels
        #
        # Returns: Nothing.
        next $width $height
        $_photo blank
        $_photo configure -width $width -height $height

        return {}
    }

    method tick {dt} {
        # Advances the player and copies the frame into the photo if it changed.
        #
        # dt - Elapsed time in milliseconds
        #
        # Returns: 1 if the frame changed, 0 otherwise.
        set changed [next $dt]
        if {$changed} {
            my Blit
        }

        return $changed
    }

    method Blit {} {
        # Copies the current frame into the photo.
        #
        # Returns: Nothing.
        lassign [my size] width height
        # "put" composites over the old pixels, so clear them first.
        $_photo blank
        $_photo put [::dotlottie::rgba2png [my data] $width $height] -format png

        return {}
    }
}