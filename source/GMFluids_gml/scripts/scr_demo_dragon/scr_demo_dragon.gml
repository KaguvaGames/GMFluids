// The showcase: a dragon breathes fire at a knight. The fluid is a plane in the middle of a 3D hall; its picture, blurred, is the light of the hall.

#macro HALL_LEFT (-9.5)
#macro HALL_TOP 9.6
#macro HALL_SCALE 0.01

#macro DRAGON_SKIN #3c7a4c
#macro DRAGON_BELLY #c8b070
#macro STEEL #98a0b0

/// Turned by an angle in the picture's plane (x to the right, z up), at a place, in a size.
function demo_place(px, pz, angle, size = 1, py = 0, wide = 1) {
    var c = dcos(angle) * size, s = dsin(angle) * size;
    return [c, 0, s, 0, 0, size * wide, 0, 0, -s, 0, c, 0, px, py, pz, 1];
}

/// few: only the hall, for the page that burns in it
function demo_hall_parts(few = false) {
    var P = {};
    P.hall = demo_model(function(b) {
        // back wall, floor, columns
        demo_box(b, -26, -5.2, -0.2, 26, -4.8, 13, #8c8478, 8);
        demo_patch(b, 1, 1, function(u, v) { return [-26 + u * 52, -5 + v * 17, 0]; }, #7c746c, 9);
        for (var i = -3; i <= 3; i++) demo_box(b, i * 6.8 - 0.85, -4.9, 0, i * 6.8 + 0.85, -4.2, 13, #7c7468, 7);
        demo_box(b, -26, -4.9, 0, 26, -4.4, 0.7, #6c665c, 7);
        // beams under the roof
        for (i = -8; i <= 8; i++) demo_box(b, i * 3.4 - 0.25, -5, 9.7, i * 3.4 + 0.25, 3, 10.3, #4c3828, 0);
        demo_box(b, -26, -0.35, 9.35, 26, 0.35, 9.8, #54402c, 0);
        // banners
        for (i = -1; i <= 1; i += 2) demo_patch(b, 6, 10, method({ i: i }, function(u, v) { return [i * 6.8 - 0.6 + u * 1.2, -4.05 + 0.08 * dsin(u * 500 + v * 200), 8.4 - v * (3.2 + 0.5 * (1 - abs(u - 0.5) * 2))]; }), function(u, v) { return abs(u - 0.5) < 0.12 || abs(v - 0.3) < 0.05 ? #d8a838 : #8c1c28; }, 0);
    });
    if (few) return P;
    // a stone that has fallen from the roof: fire goes round it
    P.stone = demo_model(function(b) {
        demo_pole(b, 0, -1.1, 0.42, 0, 1.1, 0.42, 0.52, 0.52, #8c8478, 7, 0, 30);
        demo_patch(b, 30, 1, function(u, v) { return [dcos(u * 360) * 0.52 * v, 1.1, 0.42 + dsin(u * 360) * 0.52 * v]; }, #a09888, 0);
    });
    P.neck = demo_model(function(b) {
        demo_patch(b, 22, 6, function(u, v) { var k = 0.88 + 0.16 * sin(pi * v); return [v * 1.2 - 0.6, dcos(u * 360) * 0.80 * k, dsin(u * 360) * k]; }, function(u, v) { return dsin(u * 360) < -0.45 ? DRAGON_BELLY : merge_colour(DRAGON_SKIN, #1c4030, clamp(dsin(u * 360), 0, 1) * 0.7); }, 2, 3);
        // a spike
        demo_patch(b, 8, 5, function(u, v) { return [-0.25 - v * 0.55 + dcos(u * 360) * 0.32 * (1 - v), dsin(u * 360) * 0.09 * (1 - v), 0.85 + v * 0.75]; }, function(u, v) { return merge_colour(#285038, #d8b468, v); }, 0);
    });
    P.body = demo_model(function(b) {
        demo_loft(b, [[-13, 0.6, 0.1, 0.1], [-10, 0.7, 0.5, 0.5], [-7, 1.2, 1.0, 1.0], [-4.4, 1.9, 1.6, 1.7], [-2.2, 2.2, 1.8, 2.0], [-0.4, 2.5, 1.5, 1.7], [0.7, 3.0, 1.0, 1.2], [1.0, 3.2, 0.1, 0.1]], function(v, up, side) { return up < -0.4 ? DRAGON_BELLY : merge_colour(DRAGON_SKIN, #1c4030, clamp(up, 0, 1) * 0.7); }, 2.2, 30, 40, 2);
        var i, s;
        for (i = 0; i < 9; i++) { s = 0.55 + 0.35 * sin(pi * i / 9); demo_patch(b, 6, 4, method({ i: i, s: s }, function(u, v) { return [-9 + i * 1.05 - v * 0.6 * s + dcos(u * 360) * 0.42 * s * (1 - v), dsin(u * 360) * 0.1 * (1 - v), 1.3 + i * 0.36 - max(0, i - 6) * 0.05 + v * 1.0 * s]; }), function(u, v) { return merge_colour(#285038, #d8b468, v); }, 0); }
        // front legs with claws
        for (s = -1; s <= 1; s += 2) {
            demo_pole(b, -0.7, s * 1.35, 2.2, 0.1, s * 1.55, 1.1, 0.62, 0.40, DRAGON_SKIN, 2, 3, 14);
            demo_pole(b, 0.1, s * 1.55, 1.15, -0.05, s * 1.6, 0.25, 0.38, 0.30, DRAGON_SKIN, 2, 3, 14);
            demo_ball(b, 0.15, s * 1.6, 0.22, 0.48, 0.24, DRAGON_SKIN, 0, 0, 12);
            for (i = -1; i <= 1; i++) demo_pole(b, 0.5, s * 1.6 + i * 0.24, 0.18, 0.85, s * 1.6 + i * 0.3, 0.02, 0.09, 0.01, #e8dcb8, 0, 0, 6);
        }
    });
    P.wing = demo_model(function(b) {
        // fingers, and skin between them
        static tips = [[-1.2, 5.4], [-3.6, 5.0], [-5.6, 3.6], [-6.6, 1.6]];
        var i;
        demo_pole(b, 0, 0, 0, 0.5, 0.2, 2.2, 0.20, 0.13, DRAGON_SKIN, 2, 3, 10);
        for (i = 0; i < 4; i++) demo_pole(b, 0.5, 0.2, 2.2, tips[i][0], 0.5, tips[i][1], 0.11, 0.02, DRAGON_SKIN, 0, 0, 8);
        for (i = 0; i < 3; i++) demo_patch(b, 8, 8, method({ p: tips[i], q: tips[i + 1] }, function(u, v) { var k = v * (1 - 0.22 * sin(pi * u)); return [0.5 + (lerp(p[0], q[0], u) - 0.5) * k, 0.2 + 0.3 * k + 0.25 * sin(pi * u) * v, 2.2 + (lerp(p[1], q[1], u) - 2.2) * k]; }), function(u, v) { return merge_colour(#a04838, #5c2830, v); }, 0);
        demo_patch(b, 8, 8, method({ p: tips[3] }, function(u, v) { return [lerp(0.5, p[0], u) * (1 - v) + lerp(0, -2.6, u) * v, 0.3, lerp(2.2, p[1], u) * (1 - v) + lerp(0, 0.2, u) * v]; }), function(u, v) { return merge_colour(#a04838, #5c2830, u); }, 0);
    });
    P.skull = demo_model(function(b) {
        demo_loft(b, [[-0.75, 0.05, 0.05, 0.05], [-0.66, 0.05, 0.60, 0.50], [-0.2, 0.12, 0.72, 0.56], [0.25, 0.12, 0.66, 0.48], [0.7, 0.02, 0.46, 0.32], [1.2, -0.02, 0.36, 0.24], [1.62, 0.02, 0.34, 0.25], [1.86, 0.0, 0.22, 0.17], [1.93, 0, 0.02, 0.02]],
            function(v, up, side) { return up < -0.55 ? #702028 : merge_colour(DRAGON_SKIN, #1c4030, clamp(up, 0, 1) * 0.7); }, 3.4, 26, 40, 2);
        var s, i;
        for (s = -1; s <= 1; s += 2) {
            // horns, brows, eyes, nostrils, teeth, ears
            demo_patch(b, 10, 12, method({ s: s }, function(u, v) { var r = 0.17 * (1 - v) + 0.01, a = v * 60; return [-0.4 - 1.7 * v + dsin(a) * 0.2 + dcos(u * 360) * r * 0.5, s * (0.34 + 0.42 * dsin(v * 100)) + dcos(u * 360) * r, 0.52 + 0.75 * v * (1.3 - v * 0.5) + dsin(u * 360) * r]; }), function(u, v) { return merge_colour(#5c4c38, #f0e0b8, v); }, 0);
            demo_patch(b, 8, 6, method({ s: s }, function(u, v) { return [0.62 - v * 0.75, s * (0.50 + 0.06 * v) + dcos(u * 360) * 0.10, 0.40 + 0.20 * v + dsin(u * 360) * 0.10 * (1.1 - v)]; }), #1c4030, 0);
            demo_ball(b, 0.33, s * 0.56, 0.33, 0.14, 0.13, #ffb020, 3, 0, 12);
            demo_patch(b, 6, 4, method({ s: s }, function(u, v) { return [0.355 + dcos(u * 360) * 0.030 * (1 - v * 0.3), s * (0.63 + 0.075 * (1 - abs(v - 0.5))), 0.33 + (v - 0.5) * 0.20]; }), #100804, 0);
            demo_ball(b, 1.74, s * 0.17, 0.17, 0.075, 0.06, #0c1410, 0, 0, 8);
            for (i = 0; i < 6; i++) demo_pole(b, 0.75 + i * 0.19, s * (0.37 - i * 0.022), -0.18, 0.77 + i * 0.19, s * (0.36 - i * 0.022), -0.40 - (i == 4 ? 0.14 : 0), 0.055, 0.005, #f4ecd0, 0, 0, 6);
            demo_patch(b, 5, 4, method({ s: s }, function(u, v) { return [-0.55 - v * 0.75, s * (0.60 + v * 0.45), 0.05 + (u - 0.5) * 0.55 * (1 - v) + v * 0.1]; }), function(u, v) { return merge_colour(DRAGON_SKIN, #a04838, v); }, 0);
        }
    });
    P.jaw = demo_model(function(b) {
        // its joint is at 0
        demo_loft(b, [[-0.25, -0.05, 0.05, 0.05], [-0.1, -0.06, 0.46, 0.20], [0.5, -0.10, 0.40, 0.16], [1.1, -0.10, 0.30, 0.12], [1.5, -0.06, 0.25, 0.11], [1.68, -0.04, 0.02, 0.02]], function(v, up, side) { return up > 0.35 ? #a03038 : (up < -0.3 ? DRAGON_BELLY : DRAGON_SKIN); }, 3.4, 22, 24, 2);
        var s, i;
        for (s = -1; s <= 1; s += 2) for (i = 0; i < 6; i++) demo_pole(b, 0.65 + i * 0.17, s * (0.33 - i * 0.022), 0.0, 0.67 + i * 0.17, s * (0.32 - i * 0.022), 0.20 + (i == 5 ? 0.10 : 0), 0.05, 0.005, #f4ecd0, 0, 0, 6);
        demo_patch(b, 8, 8, function(u, v) { return [0.1 + v * 1.25, dcos(u * 360) * 0.16 * (1.05 - v), 0.07 + dsin(u * 360) * 0.05 + 0.10 * sin(pi * v)]; }, #d84850, 0);
    });
    P.knight = demo_model(function(b) {
        var s;
        for (s = -1; s <= 1; s += 2) {
            // legs, one in front
            demo_pole(b, -0.02, s * 0.13, 0.92, 0.10 * s, s * 0.17, 0.50, 0.135, 0.105, STEEL, 6, 0, 12);
            demo_pole(b, 0.10 * s, s * 0.17, 0.52, 0.17 * s + 0.02, s * 0.18, 0.10, 0.105, 0.075, STEEL, 6, 0, 12);
            demo_ball(b, 0.10 * s, s * 0.17, 0.51, 0.12, 0.10, #c0a048, 6, 0, 10);
            demo_ball(b, 0.17 * s - 0.06, s * 0.18, 0.07, 0.17, 0.085, STEEL, 6, 0, 10);
            demo_ball(b, 0.0, s * 0.34, 1.42, 0.17, 0.15, STEEL, 6, 0, 12);
        }
        demo_patch(b, 18, 12, function(u, v) { var r = [0.17, 0.23, 0.26, 0.20, 0.10], t = v * 3.999, i = floor(t), k = lerp(r[i], r[i + 1], t - i); return [dcos(u * 360) * k * 0.85, dsin(u * 360) * k, 0.88 + v * 0.66]; }, function(u, v) { return v < 0.14 ? #704830 : STEEL; }, 6);
        demo_patch(b, 18, 3, function(u, v) { return [dcos(u * 360) * (0.20 + 0.07 * v), dsin(u * 360) * (0.22 + 0.06 * v), 0.96 - v * 0.24]; }, #8c1c28, 0);
        // helmet, its eyes, a red plume
        demo_patch(b, 18, 10, function(u, v) { var e = v * 125 - 35, k = v < 0.02 ? 0.8 : 1; return [dcos(u * 360) * dcos(e) * 0.185 * k, dsin(u * 360) * dcos(e) * 0.165 * k, 1.72 + dsin(e) * 0.20]; }, STEEL, 6);
        demo_box(b, -0.200, -0.12, 1.725, -0.150, 0.12, 1.755, #080808, 0);
        demo_box(b, -0.215, -0.012, 1.60, -0.150, 0.012, 1.90, #c0a048, 6);
        demo_patch(b, 10, 10, function(u, v) { var k = sin(pi * (0.12 + 0.88 * (1 - v))) * 0.105; return [0.02 + v * 0.44 + dcos(u * 360) * k * 0.7, dsin(u * 360) * k * 0.7, 1.97 + 0.18 * sin(pi * v * 0.8) - v * v * 0.30 + dcos(u * 360) * k]; }, function(u, v) { return merge_colour(#e02838, #901020, v); }, 0);
    });
    P.cape = demo_model(function(b) {
        demo_patch(b, 14, 12, function(u, v) { return [0.18 + v * 0.42 + 0.04 * dsin(u * 900) * v, (u - 0.5) * (0.46 + v * 0.40), 1.45 - v * 1.15]; }, function(u, v) { return merge_colour(#b02030, #601018, v); }, 0);
    });
    // it looks to -x, its middle at 0
    P.shield = demo_model(function(b) {
        demo_patch(b, 28, 10, function(u, v) { return [-0.16 * (1 - v * v), dcos(u * 360) * 0.56 * v, dsin(u * 360) * 0.72 * v]; }, function(u, v) { var py = dcos(u * 360) * v, pz = dsin(u * 360) * v; return v > 0.86 ? STEEL : (abs(py) < 0.13 || abs(pz) < 0.10 ? #e8c048 : #2848a0); }, 6);
        demo_patch(b, 28, 1, function(u, v) { return [v * 0.05, dcos(u * 360) * 0.57, dsin(u * 360) * 0.73]; }, STEEL, 6);
        demo_ball(b, -0.17, 0, 0, 0.09, 0.09, #e8c048, 6, 0, 12);
    });
    P.arm = demo_model(function(b) {
        demo_pole(b, 0, 0, 0, 0.34, 0, 0, 0.085, 0.07, STEEL, 6, 0, 10);
        demo_ball(b, 0.34, 0, 0, 0.085, 0.085, #c0a048, 6, 0, 10);
        demo_pole(b, 0.34, 0, 0, 0.66, 0, 0, 0.07, 0.06, STEEL, 6, 0, 10);
        demo_ball(b, 0.70, 0, 0, 0.085, 0.08, STEEL, 6, 0, 10);
    });
    P.sword = demo_model(function(b) {
        demo_pole(b, -0.14, 0, 0, 0.10, 0, 0, 0.026, 0.026, #503020, 0, 0, 8);
        demo_pole(b, 0.10, 0, -0.17, 0.10, 0, 0.17, 0.028, 0.028, #e8c048, 6, 0, 8);
        demo_ball(b, -0.16, 0, 0, 0.045, 0.045, #e8c048, 6, 0, 8);
        demo_patch(b, 4, 2, function(u, v) { var k = v > 0.9 ? 0.02 : 1; return [0.10 + v * 1.45, dcos(u * 360) * 0.012 * k, dsin(u * 360) * 0.045 * k]; }, #d8e0ec, 6);
    });
    P.sweet = demo_model(function(b) {
        demo_patch(b, 16, 8, function(u, v) { var k = min(1, sin(pi * clamp(v, 0.02, 0.98)) * 2.4); return [(v - 0.5) * 0.30, dcos(u * 360) * 0.125 * k, dsin(u * 360) * 0.125 * k]; }, c_white, 0);
    });
    return P;
}

function PageDragon() : DemoPage() constructor {
    film_seconds = 25;
    shot_frames = 150;
    film = global.demo.film != "" || global.demo.testing;
    parts = demo_hall_parts();
    fluid = fluids_create(0, 0, 1900, 1000, { cell: 7, open: ["top", "left", "right"], passes: 24 });
    fluids_preset(fluid, "fire");
    with (fluid) { smoke = 3; lift = 330; swirl = 15; rough = 900; cool = 0.75; cool_hot = 2.4; fade_seconds = 3.4; weight = -34; colour_smoke = #5c5654; light_colour = #c8d4f0; dark_colour = #586078; light_direction = 70; brightness = 1.5; calm = 0.55; }
    fluids_set_walls(fluid, method(self, function() { draw_walls(); }));
    t = 0; clock = 0;
    view = -1; near = [-1, -1]; wide = [-1, -1]; glow = [-1, -1]; fire = -1;
    head = [-5.2, 3.6]; pitch = 0; open = 0; breath = 0; soft_ = false; throat = 0;
    shield = [1.25, 1.25]; lean = 0; hot = 0; sword = 100; sweet = 0; brown = 0; hold = false; heart = false; crouch = 0;
    eye = [0, 13, 3]; at = [0, 0, 3]; fov = 42;
    aim = -14; last_x = 0; orbit = 0;
    if (!film) {
        demo_button(1000, 660, 260, "Breathe fire", method(self, function() { if (clock > 6) clock = 0; }));
        demo_button(790, 660, 200, "Marshmallow", method(self, function() { clock = 11; }));
    }
    static smooth = function(a, b, v) { v = clamp((v - a) / (b - a), 0, 1); return v * v * (3 - 2 * v); };
    /// a place in the hall, in the fluid's numbers
    static fx = function(x) { return (x - HALL_LEFT) / HALL_SCALE; };
    static fz = function(z) { return (HALL_TOP - z) / HALL_SCALE; };
    static to = function(px, pz) { return [head[0] + (px * dcos(pitch) - pz * dsin(pitch)) * 1.25, head[1] + (px * dsin(pitch) + pz * dcos(pitch)) * 1.25]; };
    static draw_walls = function() {
        draw_set_colour(c_white);
        draw_rectangle(-50, fz(0), 1950, 1100, false);
        draw_circle(fx(-1.6), fz(0.42), 50, false);
        draw_rectangle(-50, fz(9.8), fx(HALL_LEFT + 30), fz(9.4), false);
        // the shield and the one behind it
        var a = lean, x1 = shield[0] - dsin(a) * 0.95, z1 = shield[1] + dcos(a) * 0.95, x2 = shield[0] + dsin(a) * 0.95, z2 = shield[1] - dcos(a) * 0.95;
        draw_line_width(fx(x1), fz(z1), fx(x2), fz(z2), 17);
        draw_line_width(fx(shield[0] + 0.75), fz(1.9 - crouch), fx(shield[0] + 0.75), fz(0), 40);
        draw_circle(fx(shield[0] + 0.70), fz(2.25 - crouch), 25, false);
        // its head, but not the mouth
        var p = to(-0.6, 0.1), q = to(0.9, 0.12);
        draw_line_width(fx(p[0]), fz(p[1]), fx(q[0]), fz(q[1]), 70);
    };
    static step = function(dt) {
        var D = global.demo, p, q, k, i, s, a, power_, was;
        t += dt; clock += dt;
        was = clock - dt;
        // ---- what happens when
        var draw_in = smooth(0, 1.3, clock) * (1 - smooth(1.45, 1.7, clock)), first = smooth(1.45, 1.75, clock) * (1 - smooth(7.2, 7.7, clock));
        var draw_in2 = smooth(11.2, 12.2, clock) * (1 - smooth(12.3, 12.6, clock)), second = smooth(12.3, 12.7, clock) * (1 - smooth(16.4, 16.9, clock)), puff = smooth(17.6, 18.0, clock) * (1 - smooth(18.2, 18.6, clock));
        breath = max(first, second * 0.55);
        soft_ = second > 0;
        throat = max(draw_in, draw_in2, breath);
        open = lerp(open, max(first * 27, second * 17, puff * 12, draw_in * 6, draw_in2 * 6) + 2, 1 - exp(-dt * 12));
        a = 1.4 * dsin(t * 80);
        head = [-5.3 - 0.75 * draw_in + 0.55 * first - 0.3 * draw_in2 + 0.35 * second + 0.1 * dsin(t * 47), 3.75 + 0.85 * draw_in - 0.55 * first + 0.2 * draw_in2 - 0.75 * second - 0.5 * smooth(8, 10, clock) + 0.08 * dsin(t * 61)];
        pitch = 12 * draw_in - 17 * first + 8 * draw_in2 - 9 * second - 6 * (1 - throat) + 7 * puff + a * (0.4 + first) + dsin(t * 700) * first * 0.8;
        // the knight
        crouch = 0.32 * max(smooth(0.6, 1.4, clock) * (1 - smooth(7.6, 8.8, clock)));
        lean = lerp(lean, 14 * first + 3 + dsin(t * 1500) * first * 1.2, 1 - exp(-dt * 8));
        shield = [1.25 + 0.10 * first + dsin(t * 1900) * 0.012 * first + 0.9 * smooth(9.8, 10.8, clock) * (1 - smooth(23, 24, clock)) * 0, 1.42 - crouch * 0.9 - 0.62 * smooth(8.6, 9.6, clock)];
        hot = lerp(hot, first, 1 - exp(-dt * (first > 0.5 ? 0.35 : 0.5)));
        sweet = smooth(9.6, 10.4, clock);
        sword = 78 - 88 * smooth(9.8, 11.0, clock) + 62 * smooth(17.2, 18.2, clock) + 1.5 * dsin(t * 90);
        brown = clamp(brown + second * dt * 0.30, 0, 1);
        if (was <= 0.02) brown = 0;
        // ---- what the fluid gets
        k = to(1.55, -0.20);
        a = pitch - open * 0.28;
        if (breath > 0.02) {
            s = soft_ ? 2100 : 1600;
            for (i = 0; i < 4; i++) {
                q = to(1.25 + i * 0.22, -0.18 - i * 0.05);
                fluids_add(fluid, fx(q[0]), fz(q[1]), 17 + i * 3 + 7 * breath, { heat: 0.42 + breath * 0.38, vx: dcos(a + 5 * dsin(t * 900 + i * 60)) * s * breath, vy: -dsin(a + 5 * dsin(t * 900 + i * 60)) * s * breath, push: 0.9 });
            }
        }
        else if (puff > 0.02) fluids_add(fluid, fx(k[0]), fz(k[1]), 16, { colour: #b8b0b0, amount: puff * 0.5, vx: 200, vy: -60, push: 0.5 });
        // breath from its nose
        q = to(1.95, 0.22);
        if (throat < 0.3 && clock < 18.6) fluids_add(fluid, fx(q[0]), fz(q[1]), 9, { colour: #6c6464, amount: 0.22 + 0.2 * dsin(t * 130), vx: 130, vy: -70, push: 0.35 });
        if (draw_in > 0.3 || draw_in2 > 0.3) fluids_add(fluid, fx(k[0] + 0.3), fz(k[1]), 40, { vx: -260, vy: -40, push: 0.3, heat: 0.10 });
        // last, a heart
        if ((was < 19.6 && clock >= 19.6) || (was < 19.8 && clock >= 19.8)) fluids_paint(fluid, method(self, function() {
            draw_primitive_begin(pr_trianglefan);
            draw_vertex_colour(fx(-0.9), fz(4.6), #f8a0b0, 1);
            for (var i = 0; i <= 60; i++) { var a = i * 6, s = dsin(a); draw_vertex_colour(fx(-0.9) + 9.5 * 16 * s * s * s, fz(4.7) - 9.5 * (13 * dcos(a) - 5 * dcos(2 * a) - 2 * dcos(3 * a) - dcos(4 * a)), i mod 2 == 0 ? #f05070 : #e84868, 1); }
            draw_primitive_end();
        }));
        s = smooth(18.7, 19.4, clock);
        // for the heart the air is still
        fluid.calm = lerp(0.55, 0.002, s); fluid.weight = lerp(-34, -14, s); fluid.swirl = lerp(15, 0, s); fluid.fade_seconds = lerp(3.4, 9, s);
        fluid.rough = 900 * (1 - s);
        // then a breeze takes it away
        s = smooth(22.3, 23.2, clock);
        if (s > 0) {
            fluid.calm = lerp(fluid.calm, 0.6, s); fluid.swirl = 9 * s; fluid.weight = lerp(-14, -40, s); fluid.fade_seconds = lerp(9, 2.5, s);
            for (var i = 0; i < 4; i++) fluids_add(fluid, fx(-2.1 + i * 0.8), fz(3.9 + 0.5 * dsin(t * 160 + i * 100)), 60, { vx: 190, vy: -60 + 120 * dsin(t * 230 + i * 90), push: 0.10 * s });
        }
        fluids_set_walls(fluid, method(self, function() { draw_walls(); }));
        fluids_update(fluid, dt);
        if (!film && clock > 25) clock = 25;
        // ---- the camera
        if (film) {
            var a1 = smooth(1.6, 5.6, clock), a2 = smooth(7.0, 10.2, clock), a3 = smooth(10.6, 12.6, clock), a4 = smooth(16.6, 19.4, clock);
            eye = [-3.0 + 4.1 * a1 - 1.6 * a2 + 1.1 * a3 - 0.6 * a4, 12.0 - 4.7 * a1 + 3.6 * a2 - 4.6 * a3 + 2.4 * a4, 2.6 - 0.8 * a1 + 1.0 * a2 - 1.1 * a3 + 1.7 * a4];
            at = [-3.2 + 3.8 * a1 - 1.8 * a2 + 0.9 * a3 - 0.3 * a4, 0, 3.0 - 0.9 * a1 + 1.0 * a2 - 0.9 * a3 + 1.75 * a4];
            fov = 45;
        }
        else {
            if (D.held && !D.over_ui) orbit = clamp(orbit - (D.mx - last_x) * 0.12, -40, 40);
            last_x = D.mx;
            eye = [-1.4 + 11.5 * dsin(orbit), 11.5 * dcos(orbit), 3.0];
            at = [-1.6, 0, 3.1]; fov = 45;
        }
    };
    static canvas = function(s, w, h) {
        if (surface_exists(s) && (surface_get_width(s) != w || surface_get_height(s) != h)) surface_free(s);
        return surface_exists(s) ? s : surface_create(w, h);
    };
    static blur = function(from, pair, w, h, reach, least) {
        for (var i = 0; i < 2; i++) {
            pair[@ i] = canvas(pair[i], w, h);
            surface_set_target(pair[i]);
            shader_set(shd_demo_glow);
            shader_set_uniform_f(shader_get_uniform(shd_demo_glow, "u_way"), i == 0 ? reach / w : 0, i == 0 ? 0 : reach / h, i == 0 ? least : 0);
            draw_surface_stretched(i == 0 ? from : pair[0], 0, 0, w, h);
            shader_reset();
            surface_reset_target();
        }
    };
    static part = function(p, m, heat = 0, lamp = 1) {
        shader_set_uniform_f(u_glow, heat, 1, t, lamp);
        matrix_set(matrix_world, m);
        vertex_submit(p, pr_trianglelist, -1);
    };
    static models = function() {
        static S = shd_demo_model;
        var i, k, p, a, b, c, m, P = parts, one = matrix_build_identity();
        u_glow = shader_get_uniform(S, "u_glow");
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_eye"), eye[0], eye[1], eye[2]);
        shader_set_uniform_f(shader_get_uniform(S, "u_place"), HALL_LEFT, HALL_TOP, 1 / 19, 1 / 10);
        shader_set_uniform_f(shader_get_uniform(S, "u_tint"), 1, 1, 1);
        texture_set_stage(shader_get_sampler_index(S, "u_near_map"), surface_get_texture(near[1]));
        texture_set_stage(shader_get_sampler_index(S, "u_wide_map"), surface_get_texture(wide[1]));
        texture_set_stage(shader_get_sampler_index(S, "u_fire_map"), surface_get_texture(fire));
        part(P.hall, one);
        part(P.stone, demo_place(-1.6, 0, 0));
        // the dragon: body, wings, a neck that follows the head
        part(P.body, demo_place(-9.6, 0, 0, 1.0));
        for (i = -1; i <= 1; i += 2) part(P.wing, demo_place(-10.4, 4.0, -6 + 5 * dsin(t * 60) + 8 * breath, 1.05, i * 1.0, i));
        var bx = -9.2, bz = 3.0, hx = head[0] - dcos(pitch) * 0.5, hz = head[1] - dsin(pitch) * 0.5, c1x = -8.0, c1z = 6.2, c2x = hx - 1.9 * dcos(pitch - 14), c2z = hz - 1.9 * dsin(pitch - 14);
        for (i = 0; i <= 13; i++) {
            k = i / 13; a = 1 - k;
            p = [a * a * a * bx + 3 * a * a * k * c1x + 3 * a * k * k * c2x + k * k * k * hx, a * a * a * bz + 3 * a * a * k * c1z + 3 * a * k * k * c2z + k * k * k * hz];
            b = [a * a * (c1x - bx) + 2 * a * k * (c2x - c1x) + k * k * (hx - c2x), a * a * (c1z - bz) + 2 * a * k * (c2z - c1z) + k * k * (hz - c2z)];
            // fire comes up the throat
            c = throat * max(0, 1 - abs(k - frac(t * 1.6)) * 5) * 0.35 * k;
            part(P.neck, demo_place(p[0], p[1], darctan2(b[1], b[0]), lerp(1.12, 0.60, power(k, 0.7))), c);
        }
        m = demo_place(head[0], head[1], pitch, 1.25);
        part(P.skull, m, 0, 1.2 + breath);
        p = to(-0.1, -0.22);
        part(P.jaw, demo_place(p[0], p[1], pitch - open, 1.25), throat * 0.12);
        // the knight
        b = 1.28; a = shield[0] + 0.75;
        m = demo_place(a, -crouch * 1.1, 4 * (crouch > 0.1), b);
        part(P.knight, m);
        part(P.cape, demo_place(a, -crouch * 1.1, 3 * dsin(t * 90) + 16 * breath * (soft_ ? 0.2 : 1), b));
        part(P.arm, demo_place(a - 0.05, 1.80 - crouch * 1.1, 180 + 26 * (1 - (shield[1] - 0.9) * 1.1), b * 0.85, 0.44));
        part(P.shield, demo_place(shield[0], shield[1], lean, b, 0.12), hot * 0.85);
        // the other arm with the sword
        p = [a + 0.02, 1.80 - crouch * 1.1];
        c = 180 - lerp(-30, 6, sweet) - 20 * smooth(17.2, 18.2, clock);
        part(P.arm, demo_place(p[0], p[1], c, b * 0.85, -0.44));
        p = [p[0] + dcos(c) * 0.70 * b * 0.85, p[1] + dsin(c) * 0.70 * b * 0.85];
        c = 180 - sword;
        part(P.sword, demo_place(p[0], p[1], c, b, -0.44));
        if (sweet > 0.02) {
            shader_set_uniform_f(u_glow, 0, 1, t, 1);
            var tint = merge_colour(#fff4e8, #c07830, brown);
            shader_set_uniform_f(shader_get_uniform(S, "u_tint"), colour_get_red(tint) / 255, colour_get_green(tint) / 255, colour_get_blue(tint) / 255);
            part(P.sweet, demo_place(p[0] + dcos(c) * 1.42 * b, p[1] + dsin(c) * 1.42 * b, c, b * 1.25 * sweet, -0.44));
            shader_set_uniform_f(shader_get_uniform(S, "u_tint"), 1, 1, 1);
        }
        shader_reset();
        matrix_set(matrix_world, one);
    };
    static draw = function() {
        var w = surface_get_width(application_surface), h = surface_get_height(application_surface), i, S = shd_demo_post;
        gpu_push_state();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false); gpu_set_cullmode(cull_noculling); gpu_set_tex_filter(true); gpu_set_tex_repeat(false);
        // the fire alone, over black, then blurred twice: that is the light
        fire = canvas(fire, 320, 168);
        surface_set_target(fire);
        draw_clear(c_black);
        fluids_draw(fluid, 0, 0, 320 / 1900, 168 / 1000);
        surface_reset_target();
        gpu_set_blendenable(false);
        blur(fire, near, 160, 84, 1.0, 0.18);
        blur(near[1], wide, 80, 42, 1.8, 0);
        gpu_set_blendenable(true);
        // the hall
        view = canvas(view, w, h);
        surface_set_target(view);
        draw_clear(c_black);
        var up = (os_type == os_windows && os_browser == browser_not_a_browser) ? 1 : -1;
        matrix_set(matrix_view, matrix_build_lookat(eye[0], eye[1], eye[2], at[0], at[1], at[2], 0, 0, 1));
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(up * fov, up * DEMO_W / DEMO_H, 0.1, 200));
        gpu_set_ztestenable(true); gpu_set_zwriteenable(true); gpu_set_blendenable(false);
        models();
        // the fluid stands in the middle of it
        gpu_set_zwriteenable(false);
        matrix_set(matrix_world, [HALL_SCALE, 0, 0, 0, 0, 0, -HALL_SCALE, 0, 0, 1, 0, 0, HALL_LEFT, 0.05, HALL_TOP, 1]);
        fluids_draw(fluid);
        matrix_set(matrix_world, matrix_build_identity());
        surface_reset_target();
        gpu_set_ztestenable(false);
        gpu_set_blendenable(false);
        demo_flat();
        blur(view, glow, w div 4, h div 4, 1.4, 0.75);
        demo_flat();
        shader_set(S);
        texture_set_stage(shader_get_sampler_index(S, "u_glow"), surface_get_texture(glow[1]));
        texture_set_stage(shader_get_sampler_index(S, "u_heat"), surface_get_texture(glow[1]));
        shader_set_uniform_f(shader_get_uniform(S, "u_grade"), 0.55, 1.05, 0.75, t);
        shader_set_uniform_f(shader_get_uniform(S, "u_shake"), 1);
        draw_surface_stretched(view, 0, 0, DEMO_W, DEMO_H);
        shader_reset();
        gpu_pop_state();
    };
    static gui = function() { demo_text(210, 24, "Drag to look around", 17, #e8dcc8); };
    static clean = function() {
        var n = variable_struct_get_names(parts), i, m = [view, near[0], near[1], wide[0], wide[1], glow[0], glow[1], fire];
        for (i = 0; i < array_length(n); i++) vertex_delete_buffer(parts[$ n[i]]);
        for (i = 0; i < 8; i++) if (surface_exists(m[i])) surface_free(m[i]);
        fluids_destroy(fluid);
    };
}
