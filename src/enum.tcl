# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

# Enums of dotlottie_player.h. cffi converts names to values on input
namespace eval dotlottie {
    cffi::enum sequence Result {
        Success
        Error
        InvalidParameter
        ManifestNotAvailable
        AnimationNotLoaded
        InsufficientCondition
        FeatureNotEnabled
        BufferTooSmall
        InvalidArchive
        AnimationNotFound
        InvalidAnimation
    }
    cffi::enum sequence Mode {
        Forward
        Reverse
        Bounce
        ReverseBounce
    }
    cffi::enum sequence Fit {
        Contain
        Fill
        Cover
        FitWidth
        FitHeight
        None
    }
    cffi::enum sequence Status {
        Idle
        Playing
        Paused
        Stopped
        Tweening
    }
    cffi::enum sequence ColorSpace {
        ABGR8888
        ABGR8888S
        ARGB8888
        ARGB8888S
    }
    cffi::enum sequence PlayerEvent {
        Load
        LoadError
        Play
        Pause
        Stop
        Frame
        Render
        Loop
        Complete
    }
    cffi::enum sequence StateMachineEvent {
        StateMachineStart
        StateMachineStop
        StateMachineTransition
        StateMachineStateEntered
        StateMachineStateExit
        StateMachineCustomEvent
        StateMachineError
        StateMachineStringInputChange
        StateMachineNumericInputChange
        StateMachineBooleanInputChange
        StateMachineInputFired
    }
}