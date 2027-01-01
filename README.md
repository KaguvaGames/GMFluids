# GMFluids

Smoke, fire, fog and ink for GameMaker that really flow: around walls, away from a player who runs through, up where it is hot. Every function starts with `fluids_`.

![A dragon breathes fire at a knight](docs/pictures/dragon.jpg)

[The film](docs/dragon.mp4) (25 seconds): the fire goes round a shield, and the hall is lit by it. All of it is drawn by GameMaker; the dragon, the knight and the hall are made in GML.

- **Four things from one:** colour that rises or sinks, heat that burns and leaves smoke, wind, and explosions.
- **Walls are drawn:** your tiles and sprites, at their places. They may move each step.
- **Draw into it:** a text or a sprite becomes smoke.
- **Ask it:** how hot is it here, where does it blow to?
- **Liquid that fills and pours:** GameMaker's own physics particles, melted together into one smooth body.
- **The same speed on slow and fast screens:** always steps of 1/60 second.
- **No float surfaces needed:** the numbers are packed into ordinary ones. So it works in browsers and on phones that have none.
- **Only GML and shaders:** nothing to install, no extension files, all platforms.

```gml
// Create
fluid = fluids_create(0, 0, room_width, room_height);
fluids_preset(fluid, "fire");
fluids_set_walls(fluid, function() { with (obj_wall) draw_self(); });

// Step
fluids_add(fluid, torch_x, torch_y, 20, { heat: 0.9 });
fluids_push(fluid, player.x, player.y, 24, player.hspeed * 60, player.vspeed * 60);
fluids_update(fluid, delta_time / 1000000);

// Draw
fluids_draw(fluid);
```

[The guide](docs/GUIDE.md) shows everything step by step. [API.md](docs/API.md) lists the functions.

| | |
|---|---|
| ![Fire goes round the shield](docs/pictures/shield.jpg) | ![Smoke in the shape of a heart, and a marshmallow](docs/pictures/marshmallow.jpg) |
| ![Ink in water](docs/pictures/ink.jpg) | ![A player in the fog](docs/pictures/fog.jpg) |
| ![Torches](docs/pictures/torches.jpg) | ![Liquid](docs/pictures/liquid.jpg) |

## Before and now

| | The usual ways in GameMaker | With GMFluids |
|---|---|---|
| Smoke and fire | a particle system: pictures that fly straight on and through walls | flows around walls, makes whirls |
| A player runs through | nothing happens | it gives way and whirls behind |
| The same in GML | 0.8 ms on a Mac mini M1 for one of 20 passes over only 64 x 36 cells | the whole step for 256 x 144 cells: 1.5 ms, graphics card included |
| Liquid | physics particles that look like dots | one body with a surface |

Particles are still right for sparks, leaves and rain, and for hundreds of small puffs far away.

## When to use it

**A good choice for** torches, dragons, chimneys, poison gas, fog around a player, explosions, ink, magic, and backgrounds that answer to a finger.

**Better with something else:**

- **Clouds in a 3D world:** this is a flat picture. It can stand in a 3D scene, as in the film, but the camera should not go round it.
- **Water with a level:** a lake, waves, boats.
- **Exact physics:** it looks right. It isn't measured.

## Speed

One step with fire in it, from 40 steps in a row until the graphics card is done:

| | 143 x 80 cells | 256 x 144 cells | 366 x 206 cells |
|---|---:|---:|---:|
| Mac mini, Apple M1 | 1.4 ms | 1.5 ms | 1.6 ms |
| Windows PC, Intel HD 630 (built into a processor of 2017) | 1.1 ms | 2.5 ms | 4.9 ms |
| iPhone 13 | 1.9 ms | 1.9 ms | 2.0 ms |
| Pixel 9 | 1.4 ms | 1.7 ms | 2.2 ms |

On the Mac mini and the phones more cells cost little: the graphics card works while GML prepares the next step, and GML is the slower of the two there.

`fluids_sense`, for `fluids_get`: 0.3 ms on the Mac mini, 0.6 ms on the Windows PC, 0.7 ms on the iPhone and 0.8 ms on the Pixel. `fluids_draw` is one more picture.

- The phones were measured in one short test. A phone that gets warm is slower. For older ones start with `{ cell: height / 80, fine: 2, passes: 12 }`, and look.
- In a browser (Edge on a laptop with an Intel Iris Xe that was busy with other work, so only roughly): 2.9, 3.6 and 6 ms for the three sizes. GML is much slower there: the demo's pages with many flames or fish ran at 8 to 26 pictures a second. Without a graphics card a browser is far too slow for this.
- Games compiled with YYC were not measured. They run GML faster.

## Results of the tests

The demo tests itself: wrong input, still air stays exactly still, what flows into a cell flows out of it, nothing goes through walls, a wind of 60 pixels a second carries a spot 60 pixels in a second, fire rises and ink sinks, the same at 30, 60 and 144 pictures a second, with and without float surfaces, after surfaces were lost, and the drawn pixels.

| Where | Result |
|---|---|
| Windows PC, Intel HD 630 | 182 of 182 checks pass |
| macOS, Mac mini M1 | 182 of 182 checks pass |
| Linux, Ubuntu 24.04 in a virtual machine | 182 of 182 checks pass |
| HTML5, Microsoft Edge on a laptop, Intel Iris Xe | 182 of 182 checks pass |
| Android 15 emulator, arm64 | 178 of 178 checks pass |
| iOS simulator | 178 of 178 checks pass |
| Pixel 9, a real phone | 178 of 178 checks pass |
| iPhone 13, a real phone | 178 of 178 checks pass |

**Never tried:** Firefox, Safari and Chrome, dedicated graphics cards, and games compiled with YYC.

## Install

Copy these into your project: the scripts `GMFluids`, `GMFluids_draw` and `GMFluids_liquid`, and all shaders whose names start with `shd_fluids_` (13). GameMaker 2024.14.

The demo is [source/GMFluids_gml/GMFluids.yyp](source/GMFluids_gml/GMFluids.yyp). Among its pages: a dragon's fire against a shield, koi that stir a pond, a car in a wind tunnel, a blaze that water puts out, and a tower of glasses.

## Limits

- **2D:** one plane, up to 1024 cells wide.
- **Walls don't push.** When a wall moves, add `fluids_push` at its place.
- **Things are not carried by it** on their own: read `fluids_get` and move them.
- **`fluids_sense` waits for the graphics card.** In browsers its answer can be a picture old.
- **Not the same to the last digit** on all graphics cards. Don't let an online game decide by it.
- **It can't be saved.** After loading it starts empty.
- **HTML5** needs WebGL, which GameMaker uses by default.

## Other extensions

YoYo Games has no fluid extension. There are ports of WebGL fluid demos for GameMaker; we know of none with walls, fire and packed numbers, but one may exist.

## Support

GMFluids is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE): free, with the line "Uses GMFluids by Kaguva" in your credits. The demo's font is Noto Sans (SIL Open Font License), and the method has its own history: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).
