# dotLottie.tcl

<p align="center">
  <img src="examples\assets\dotlottie-dark.gif#gh-dark-mode-only">
  <img src="examples\assets\dotlottie.gif#gh-light-mode-only">
</p>

A binding for the C API of
[dotlottie-rs](https://github.com/LottieFiles/dotlottie-rs), to play Lottie
(`.json`) and dotLottie (`.lottie`) animations from Tcl/Tk.

## Requirements

- [Tcl/Tk](https://www.tcl.tk/) 8.6 or higher
- [tcl-cffi](https://github.com/apnadkarni/tcl-cffi) >= 2.0
- `huddle` package from [Tcllib](https://core.tcl-lang.org/tcllib/doc/trunk/embedded/index.md)
- The dotlottie-rs native library (not included)

## Library

Prebuilt libraries are available on the [dotlottie-rs releases](https://github.com/LottieFiles/dotlottie-rs/releases) page.
Download the one for your platform and copy it to the root of this repository:

> [!NOTE]
> The library must be in the folder named after your platform, as returned
> by `[platform::generic]`, at the root of this repository:

| `platform::generic` | File |
|---------------------|------|
| win32-x86_64  | `./win32-x86_64/lib/dotlottie_player.dll` |
| linux-x86_64  | `./linux-x86_64/lib/libdotlottie_rs.so` |
| macos(x)-x86_64 | `./macos(x)-x86_64/lib/libdotlottie_rs.dylib` |
| macos(x)-arm    | `./macos(x)-arm/lib/libdotlottie_rs.dylib` |

The library can also be stored anywhere else: set the `DOTLOTTIE_LIB`
environment variable to its **full path**, in your shell or in your script
before loading the package.

### Building from source

In a clone of [dotlottie-rs](https://github.com/LottieFiles/dotlottie-rs):

```bash
make native              # Linux, macOS
make windows-x86_64      # Windows, after "make windows-setup"
```

## Quick Start

```tcl
proc loop {player last} {
    # Advances the animation by the elapsed time, every 16 ms.
    #
    # player - Player object
    # last   - Time of the previous call, in microseconds
    #
    # Returns: Nothing.
    set now [clock microseconds]
    $player tick [expr {($now - $last) / 1000.0}] ;# elapsed time in ms
    after 16 [list loop $player $now]
}

package require Tk
package require dotlottie

set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo 300 300]
$player load bouncy_ball.json

pack [label .anim -image $photo]
loop $player [clock microseconds]
```

Without Tk, `dotlottie::Player` gives the raw pixels:

```tcl
set player [dotlottie::Player new 300 300 ABGR8888]
$player load anim.lottie
$player tick 16
set bytes [$player data]
```

| Color space | Use |
|---|---|
| `ABGR8888S` (default) | RGBA, straight alpha (Tk) |
| `ABGR8888` | RGBA, premultiplied alpha |
| `ARGB8888S`, `ARGB8888` | BGRA variants |

## Examples

See the **[examples](/examples)** folder for all demos.

## Limitations

- The `OpenGL/WebGPU` targets, the `asset resolver`, the `bezier path` slot and the
`Android` initialization (`dotlottie_init_android`) are not wrapped.

## License

[MIT](LICENSE). The animations in examples/assets come from dotlottie-rs, see [their license](examples/assets/LICENSE).

## Changes
*  **27-Dec-2026** : 0.1
   - Initial release.
*  **29-Dec-2026** : 0.2
   - Bump dotlottie-rs version to `0.1.64`
   - Optimize dotlottie::rgba2png proc 
   - Adds API documentation.