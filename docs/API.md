# API

Two TclOO classes: 
- `dotlottie::Player` renders into a memory buffer, without Tk.
- `dotlottie::TkPlayer` inherits from it and draws into a Tk photo image.

## dotlottie::Player

```tcl
set player [dotlottie::Player new width height ?colorSpace?]
$player destroy
```

`colorSpace`: `ABGR8888S` (default, straight alpha), `ABGR8888` (premultiplied), `ARGB8888S` or `ARGB8888`.

### Loading

| Method | Description |
|--------|-------------|
| `load file` | Loads a .lottie or .json file and starts playing it. Releases the current state machine. |
| `loadData json` | Loads an animation from a JSON string and starts playing it. Releases the current state machine. |
| `loadAnimation id` | Switches to another animation of the loaded .lottie file. Releases the current state machine. |
| `manifest` | Gets the manifest of the loaded .lottie file. Returns a JSON string. |
| `animationId` | Gets the id of the current animation. Returns a string. |

### Playback

| Method | Description |
|--------|-------------|
| `play` | Starts or resumes playback. Does nothing if already playing. |
| `pause` | Pauses playback. |
| `stop` | Stops playback. |
| `status` | Gets the playback status. Returns: Idle, Playing, Paused, Stopped or Tweening. |
| `isComplete` | Tells whether the animation has completed playback. Returns: 1 if complete, 0 otherwise. |

### Settings

| Method | Description |
|--------|-------------|
| `speed ?value?` | Sets and/or gets the playback speed. Returns the current speed. |
| `mode ?mode?` | Sets and/or gets the playback mode. Returns the current mode. |
| `loop ?bool?` | Enables or disables looping, or gets its state. Returns: 1 if looping, 0 otherwise. |
| `loopCount ?count?` | Sets and/or gets the number of loops. Returns the current loop count. |
| `autoplay ?bool?` | Sets and/or gets the autoplay flag. Returns: 1 if autoplay is enabled, 0 otherwise. |
| `interpolation ?bool?` | Sets and/or gets frame interpolation. Returns: 1 if interpolation is enabled, 0 otherwise. |
| `volume ?value?` | Sets and/or gets the audio volume. Requires a library built with audio support. Returns the current volume. |
| `background ?r g b ?a??` | Sets and/or gets the background color. Returns a list {r g b a}. |
| `layout ?fit ?alignX? ?alignY??` | Sets and/or gets how the animation fits in the frame. Returns a list {fit alignX alignY}. |

### Frames, segments and markers

| Method | Description |
|--------|-------------|
| `frame ?number?` | Sets and/or gets the current frame. Returns the current frame number. |
| `totalFrames` | Gets the number of frames. Returns a double value. |
| `duration` | Gets the duration of the animation. Returns a double value, in milliseconds. |
| `currentLoop` | Gets the number of completed loops. Returns an integer. |
| `animationSize` | Gets the native size of the animation. Returns a list {width height}. |
| `segment ?start end \| {}?` | Sets, clears or gets the played frame range. Returns a list {start end} without argument, otherwise nothing. |
| `markers` | Gets the markers of the animation. Returns a list of {name start end}. |
| `marker ?name?` | Sets and/or gets the active marker. Returns the active marker name, or "" if none. |

### Themes

| Method | Description |
|--------|-------------|
| `theme ?id?` | Sets, resets and/or gets the active theme. Returns the active theme id, or "" if none. |
| `themeData json` | Applies a theme given as data. |

### Slots

| Method | Description |
|--------|-------------|
| `slotIds` | Gets the slot ids of the animation. Returns a list of ids. |
| `slotType id` | Gets the type of a slot. Returns the slot type name. |
| `slot id ?json?` | Sets and/or gets the value of a slot. Returns the slot value as a JSON string. |
| `slots ?json?` | Sets and/or gets all slots. Returns a JSON string. |
| `colorSlot id r g b` | Sets a color slot. |
| `scalarSlot id value` | Sets a scalar slot. |
| `textSlot id text` | Changes the string of a text slot, keeping its font, size and color. |
| `vectorSlot id x y` | Sets a 2D vector slot. |
| `positionSlot id x y` | Sets a 2D position slot. |
| `imageSlot id src` | Sets the source of an image slot. |
| `clearSlot id` | Clears a slot. |
| `clearSlots` | Clears all slots. |
| `resetSlot id` | Restores the default value of a slot. |
| `resetSlots` | Restores the default value of all slots. |

### State machine

| Method | Description |
|--------|-------------|
| `smLoad id` | Loads a state machine of the loaded .lottie file. |
| `smLoadData json` | Loads a state machine from a JSON definition. |
| `smLoaded` | Tells whether a state machine is loaded. Returns: 1 if loaded, 0 otherwise. |
| `smDefinition id` | Gets the definition of a state machine. Returns a JSON string. |
| `smStart ?whitelist? ?requireUserInteraction?` | Starts the loaded state machine. |
| `smStop` | Stops the loaded state machine. |
| `smRelease` | Releases the state machine, if any. |
| `post type x y` | Sends a pointer event to the state machine, if one is loaded. |
| `fire event` | Fires an event input of the state machine. |
| `seed seed` | Seeds the random generator of the state machine. |
| `state` | Gets the current state of the state machine. Returns the state name. |
| `smStatus` | Gets the status of the state machine. Returns a string. |
| `inputs` | Gets the inputs of the state machine. Returns a list of {name type}. |
| `input type key ?value?` | Sets and/or gets an input of the state machine. Returns the current value of the input. |
| `resetInput key` | Restores the initial value of an input. |

> [!NOTE]
> A state machine resets the background to transparent when it changes of
> state: set `background` again after `tick`.

### Events

| Method | Description |
|--------|-------------|
| `events` | Drains the player event queue. Returns a list of {type value}. value is a frame number for Frame and Render, a loop number for Loop and Complete, and empty otherwise. |
| `smEvents` | Drains the state machine event queue. Returns a list of events {type ?data ...?}, empty if no state machine is loaded. |

### Rendering

| Method | Description |
|--------|-------------|
| `resize width height` | Allocates a new rendering buffer. |
| `size` | Gets the size of the rendering buffer. Returns a list {width height}. |
| `data` | Gets the current frame as raw bytes. Returns a byte array of width * height * 4 bytes. |
| `colorSpace` | Gets the color space of the rendering buffer. Returns the color space name. |
| `tick dt` | Advances the animation, or the state machine if one is loaded, and renders the new frame. Returns: 1 if the frame changed, 0 otherwise. |

## dotlottie::TkPlayer

```tcl
set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo width height]
```

All the methods of `dotlottie::Player`, with the following changes:

| Method | Description |
|--------|-------------|
| `resize width height` | Allocates a new rendering buffer and resizes the photo. |
| `tick dt` | Advances the player and copies the frame into the photo if it changed. Returns: 1 if the frame changed, 0 otherwise. |

## Example

```tcl
proc loop {last} {
    global player
    set now [clock microseconds]
    $player tick [expr {($now - $last) / 1000.0}] ;# elapsed time in ms
    after 16 [list loop $now]
}

set photo  [image create photo]
set player [dotlottie::TkPlayer new $photo 400 400]
$player load animation.lottie

label .anim -image $photo
pack .anim
loop [clock microseconds]
```
