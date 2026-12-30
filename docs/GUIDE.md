# GMFluids: the guide

Everything is GML and shaders. There is nothing to install and nothing to build. [API.md](API.md) lists every function.

1. [The first smoke](#1-the-first-smoke)
2. [What the game puts in](#2-what-the-game-puts-in)
3. [Walls](#3-walls)
4. [Painting](#4-painting)
5. [How it behaves](#5-how-it-behaves)
6. [How it looks](#6-how-it-looks)
7. [Asking what is there](#7-asking-what-is-there)
8. [Liquid that fills and pours](#8-liquid-that-fills-and-pours)
9. [In a 3D scene](#9-in-a-3d-scene)
10. [Speed](#10-speed)
11. [Without float surfaces](#11-without-float-surfaces)
12. [When something is wrong](#12-when-something-is-wrong)

## 1. The first smoke

```gml
// Create: a place of 640 x 360 in the room
fluid = fluids_create(0, 0, 640, 360);
fluids_preset(fluid, "smoke");          // "smoke", "fire", "ink", "fog" or "magic"

// Step
fluids_add(fluid, x, y, 20, { colour: c_white, amount: 0.6, heat: 0.4 });
fluids_update(fluid, delta_time / 1000000);

// Draw: between what is behind it and what is in front of it
fluids_draw(fluid);

// Clean Up
fluids_destroy(fluid);
```

Places are those of the room, speeds are pixels in a second, colours are GameMaker's.

It is a flat picture seen from the side or from above. For a view from above, set `lift` and `weight` to 0: then nothing rises and nothing sinks.

## 2. What the game puts in

Call these each step, **before** `fluids_update`:

```gml
fluids_add(fluid, x, y, radius, { colour: #ff4080, amount: 0.5 });      // colour: ink, smoke, fog
fluids_add(fluid, x, y, radius, { heat: 0.9 });                         // fire
fluids_add(fluid, x, y, radius, { vx: 300, vy: -100 });                 // blows
fluids_push(fluid, player.x, player.y, 24, player.vx, player.vy);       // somebody runs through it
```

And once, when something happens:

```gml
fluids_burst(fluid, x, y, 60, { heat: 1, burst: 1400, colour: c_dkgray, amount: 0.5 });     // an explosion
```

`push` says how much the air obeys, 0 to 1: 0.3 is a breeze that helps along, 1 sets the speed. Up to 512 things in one step; 16 pushes cost one pass, so a hundred running enemies cost seven.

## 3. Walls

Draw them. What is more than half opaque is a wall:

```gml
fluids_set_walls(fluid, function() {
    draw_tilemap(layer_tilemap_get_id("Walls"), 0, 0);
    with (obj_rock) draw_self();
});
```

Call it again when walls move; each step is fine. The function is kept, because surfaces can be lost and must be drawn again. Walls thinner than a cell have holes.

**The sides** of the place are walls too, but for those in `open`: `fluids_create(x, y, w, h, { open: ["top", "left", "right"] })`. Without it only the top is open.

## 4. Painting

Anything that you can draw becomes smoke or ink:

```gml
fluids_paint(fluid, function() { draw_text_transformed(100, 80, "GAME OVER", 3, 3, 0); });
fluids_paint(fluid, function() { draw_sprite(spr_ghost, 0, x, y); });
fluids_paint(fluid, function() { draw_circle(200, 100, 30, false); }, true);        // white is fire
```

## 5. How it behaves

`fluids_preset` sets these; change any of them at any time.

| | |
|---|---|
| `lift` | how fast heat rises |
| `weight` | the same for colour: below 0 it rises, above 0 it sinks |
| `swirl` | keeps small whirls alive: 0 soft, 30 wild |
| `calm` | what is left of its speed after a second, 0 to 1 |
| `fade_seconds` | colour is half gone after this time; 0: it stays |
| `cool`, `cool_hot` | how fast fire dies, and its hottest parts |
| `rough` | how restless fire is |
| `smoke`, `colour_smoke` | what fire leaves |
| `wind_x`, `wind_y` | a push for all of it |
| `speed_of_time` | 0.2 is slow motion |

## 6. How it looks

| | |
|---|---|
| `solid` | 0: flat colours, 1: looks thick, lit from one side |
| `light_direction`, `light_colour`, `dark_colour` | that light, and where it doesn't reach |
| `shade` | how dark its own shadows are |
| `fire_colours` | four colours from cold to hot. Blue fire: `[#080830, #1840d0, #40a0ff, #e0f8ff]` |
| `brightness` | of fire |
| `sharp` | 1: fine threads, 0: soft |

For your own shader: `fluid.__colour[fluid.__now]` is the surface with the colours (times their amount, amount in alpha), `fluid.__fire[fluid.__now]` the one with heat in red.

**Light for the scene:** draw the fluid small over black, blur it, and use it as your light. The page "The dragon" in the demo does that (`blur` in `scr_demo_dragon`).

## 7. Asking what is there

```gml
// every few steps
if (current_step mod 6 == 0) fluids_sense(fluid);
var here = fluids_get(fluid, x, y);
if (here.heat > 0.3) hp -= 1;
hspeed += here.vx * 0.01;
```

`fluids_sense` copies a small picture (at most 64 x 64) back from the graphics card, and waits for it. See the times in the README.

## 8. Liquid that fills and pours

GameMaker has physics particles that behave like water. They look like dots. `fluids_liquid_draw` makes one body of them:

```gml
// Create: in a room with physics
liquid = fluids_liquid_create(0, 0, room_width, room_height);
physics_particle_set_radius(6);

// Draw
fluids_liquid_draw(liquid, function() {
    physics_particle_draw_ext(phy_particle_flag_water, 1, fluids_liquid_drop(), 0, 0.5, 0.5, 0, c_aqua, 1);
});
```

`draw_drops` can draw anything with the sprite `fluids_liquid_drop()`: your own drops too, with `draw_sprite_ext`. The size: radius / 12. Particles drawn with `physics_particle_draw_ext` all get the colour of that call: give each liquid its own category.

`edge` says how much must come together (smaller melts more), `clear` how much one sees through it, and `shine`, `depth`, `rim` and `light_direction` are its look.

This liquid and the smoke don't know each other.

## 9. In a 3D scene

`fluids_draw` uses the world matrix. Turn the plane upright and put it where you want:

```gml
// 1 pixel of the fluid is 0.01 of the world; x to the right, z up
gpu_set_zwriteenable(false);
matrix_set(matrix_world, [0.01, 0, 0, 0,   0, 0, -0.01, 0,   0, 1, 0, 0,   left, y, top, 1]);
fluids_draw(fluid);
matrix_set(matrix_world, matrix_build_identity());
```

Draw your models first. It is one plane, so the camera should not look at it from the side.

## 10. Speed

In this order:

1. **`cell`**: the size of a cell. Twice as large is about a quarter of the work.
2. **`fine`**: 2 instead of 3 is less than half of the work for colours.
3. **`passes`**: 20. With 10 it leaks a little into walls and looks springy.
4. **The size of the place.** Smoke in one corner needs no fluid for the whole room.

On a phone start with `{ cell: height / 80, fine: 2, passes: 12 }`.

It always moves in steps of 1/60 second, so the result is the same at 30 and at 144 pictures a second. A game that is slower than 20 pictures a second gets no more than three steps for each: the fluid is slower then, and the game doesn't choke.

## 11. Without float surfaces

Many phones and browsers can't draw into float surfaces. That is why speeds and pressure are kept in ordinary ones, each number in two bytes. That works on every platform, and in the same way.

Only colours and heat use 16-bit float surfaces, where `surface_format_is_supported(surface_rgba16float)` says yes. Elsewhere they are in 8 bits, with a little noise against steps. `{ float: false }` asks for that everywhere, to see how it looks.

## 12. When something is wrong

- **Nothing moves:** `fluids_update` needs seconds, not steps: `delta_time / 1000000`.
- **Nothing is there:** `amount` or `heat` must be more than 0, and the place inside of the fluid's.
- **Smoke stays under the top:** the top is a wall. See `open`.
- **It goes through a wall:** the wall is thinner than a cell. Draw it thicker in `fluids_set_walls` than on the screen.
- **It goes away too fast:** `fade_seconds`.
- **Shapes from `fluids_paint` are torn at once:** the air was already moving. `fluids_clear` first, or lower `swirl` and `calm`.
