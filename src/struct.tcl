# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

namespace eval dotlottie {
    cffi::Struct create Layout {
        fit {int {enum Fit}} 
        alignX float 
        alignY float
    }
    cffi::Struct create Event {
        type {int {enum PlayerEvent}} 
        data uint
    }
    cffi::Struct create SmEvent {
        type {int {enum StateMachineEvent}} 
        a SIZE_T 
        b SIZE_T 
        c SIZE_T
    }
}