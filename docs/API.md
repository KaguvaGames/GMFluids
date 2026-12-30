# GMFluids API

Written by `tools/make_api_docs.py` from the comments in the scripts; edit those, not this file. [The guide](GUIDE.md) shows how they work together.

Parameters in [brackets] can be left out. Wrong input never stops the game: the function does nothing, or returns 0, false or undefined.

## The fluid

### fluids_create

`fluids_create(x, y, width, height, [settings])`

A place full of still air or water. settings is a struct, each entry is optional: cell (the size of a cell in pixels; without it 144 cells are as high as the place), fine (3: how many pixels of colour are along one cell's side), open (["top"]: the sides where things leave it, of "left", "top", "right" and "bottom"; the others are walls), passes (20: how exactly it flows around walls), float (true: finer colours where the graphics card can).

Returns `struct` the fluid: give it to the other functions, and set its variables (see the guide) as you like. undefined when the size is no size

### fluids_destroy

`fluids_destroy(fluid)`

Frees its surfaces. Call it in Clean Up.

### fluids_preset

`fluids_preset(fluid, name)`

How it behaves and looks: "smoke", "fire", "ink" (in water), "fog" or "magic".

Returns `bool` false when there is no such preset

## What the game puts in

### fluids_add

`fluids_add(fluid, x, y, radius, what)`

Something that gives smoke, fire or a wind, for as long as you call this every step: call it before fluids_update. what is a struct, each entry is optional: colour, amount (0 to 1: how much of that colour), heat (0 to 1), vx and vy (blow at this speed), push (0 to 1: how much it obeys them; 1 when there are vx or vy).

### fluids_burst

`fluids_burst(fluid, x, y, radius, what)`

The same, but once: a puff, a drop, an explosion. burst (a speed) in what blows away from the middle to all sides.

### fluids_push

`fluids_push(fluid, x, y, radius, vx, vy)`

A thing that moves through it, at this speed: a player, a ball, a hand. Call it every step, before fluids_update.

### fluids_set_walls

`fluids_set_walls(fluid, draw)`

Walls that it flows around: draw is a function that draws them, at their places in the room, in any colour; what is more than half opaque is a wall. It is called now, and again when a surface was lost. Call this again when walls move. undefined: no walls.

### fluids_paint

`fluids_paint(fluid, draw, [fire])`

Draws anything into it: sprites and texts become smoke or ink, at their places in the room. With fire true, white is hot and black is cold.

### fluids_clear

`fluids_clear(fluid)`

Everything is still and empty again. Walls stay.

## Asking

### fluids_sense

`fluids_sense(fluid)`

Reads a small copy back from the graphics card, for fluids_get. That takes time (see the README): call it every few steps, and only when you need it. In browsers the answer can be a picture old.

### fluids_get

`fluids_get(fluid, x, y)`

What is here, as it was at the last fluids_sense: vx and vy (up to 128 cells a second), heat and amount (0 to 1).

Returns `struct`

## Moving on and drawing

### fluids_update

`fluids_update(fluid, seconds)`

Moves everything on, in steps of 1/60 second: the same at 30 and at 144 pictures a second. Call it once each step, after fluids_add and fluids_push.

### fluids_draw

`fluids_draw(fluid, [x], [y], [xscale], [yscale], [colour], [alpha])`

Draws it at its place in the room, or elsewhere. Call it in a Draw event, between what is behind it and what is in front of it.

Returns `bool` false when it couldn't

## Liquid from drops

### fluids_liquid_create

`fluids_liquid_create(x, y, width, height, [resolution])`

A window onto the room in which drops melt together. resolution: 1 is as fine as the room's pixels, 0.5 half of it and faster.

Returns `struct` the liquid: set its variables (see the guide) as you like. undefined when the size is no size

### fluids_liquid_destroy

`fluids_liquid_destroy(liquid)`

Frees its surface. Call it in Clean Up.

### fluids_liquid_draw

`fluids_liquid_draw(liquid, draw_drops)`

Draws drops as one liquid. draw_drops is a function that draws the sprite fluids_liquid_drop() at each drop's place in the room, in its colour: with physics_particle_draw_ext for all particles of a kind, or draw_sprite_ext for your own. The sprite is 64 wide: a scale of radius / 12 suits particles of that radius.

Returns `bool` false when it couldn't

### fluids_liquid_drop

`fluids_liquid_drop()`

The soft round sprite for draw_drops, 64 x 64, its origin in the middle.

Returns `asset`
