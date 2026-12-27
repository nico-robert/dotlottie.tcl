# Copyright (c) 2026 Nicolas ROBERT.
# Distributed under MIT license. Please see LICENSE for details.

cffi::alias define DLRESULT {int zero {onerror ::dotlottie::onError}}
cffi::alias define PLAYER pointer.DotLottiePlayer
cffi::alias define SM pointer.DotLottieStateMachine
cffi::alias define SIZE_T [expr {$::tcl_platform(pointerSize) == 8 ? "ulonglong" : "uint"}]
cffi::alias define STR string.utf-8