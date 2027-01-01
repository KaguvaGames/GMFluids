// A car in a wind tunnel. Its outline is drawn into the fluid as a wall; lines of smoke show where the air goes. The air brake is a wall that moves.

#macro TUNNEL_LEFT (-8)
#macro TUNNEL_TOP 6
#macro CAR_RED #c81420

/// A smooth curve through the numbers of one column of a list of rows, v from 0 to 1.
function demo_curve(rows, v, k) {
    var n = array_length(rows) - 1, t = clamp(v, 0, 1) * n, i = min(floor(t), n - 1), s = t - i, a = rows[max(0, i - 1)], p = rows[i], q = rows[i + 1], d = rows[min(n, i + 2)];
    return 0.5 * (2 * p[k] + (q[k] - a[k]) * s + (2 * a[k] - 5 * p[k] + 4 * q[k] - d[k]) * s * s + (3 * p[k] - a[k] - 3 * q[k] + d[k]) * s * s * s);
}

/// A body along x with full sides: rings of [x, height of its middle, half width, half height], round is 2, more is fuller.
function demo_hull(b, rings, full, paint, kind, mid = 0, sides = 48, steps = 64) {
    demo_patch(b, sides, steps, method({ rings: rings, full: full, mid: mid }, function(u, v) {
        var c = dcos(u * 360), s = dsin(u * 360), e = 2 / full;
        return [demo_curve(rings, v, 0), mid + sign(c) * power(abs(c), e) * max(0, demo_curve(rings, v, 2)), demo_curve(rings, v, 1) + sign(s) * power(abs(s), e) * max(0, demo_curve(rings, v, 3))];
    }), paint, kind, 0, true);
}

function demo_car_rings() {
    return {
        body: [[-4.45, 0.58, 0.02, 0.02], [-4.38, 0.58, 0.38, 0.14], [-4.0, 0.60, 0.72, 0.27], [-3.2, 0.66, 0.98, 0.39], [-2.2, 0.72, 1.08, 0.47], [-1.0, 0.76, 1.10, 0.52], [0.4, 0.80, 1.10, 0.55], [1.6, 0.82, 1.04, 0.56], [2.8, 0.82, 0.86, 0.50], [3.8, 0.82, 0.55, 0.36], [4.5, 0.84, 0.18, 0.16], [4.62, 0.84, 0.01, 0.02]],
        front: [[-3.95, 0.58, 0.01, 0.01], [-3.86, 0.58, 0.20, 0.20], [-3.4, 0.64, 0.32, 0.40], [-2.75, 0.68, 0.36, 0.50], [-2.0, 0.66, 0.33, 0.45], [-1.2, 0.58, 0.20, 0.28], [-0.6, 0.52, 0.01, 0.02]],
        rear: [[0.9, 0.56, 0.01, 0.02], [1.3, 0.62, 0.20, 0.30], [1.9, 0.70, 0.33, 0.48], [2.5, 0.72, 0.36, 0.52], [3.2, 0.70, 0.30, 0.42], [3.9, 0.66, 0.16, 0.24], [4.4, 0.64, 0.01, 0.02]],
        glass: [[-1.35, 1.16, 0.02, 0.02], [-1.15, 1.20, 0.34, 0.12], [-0.6, 1.28, 0.52, 0.30], [0.1, 1.32, 0.55, 0.37], [0.7, 1.31, 0.48, 0.35], [1.0, 1.30, 0.40, 0.30]],
        back: [[0.55, 1.28, 0.44, 0.34], [0.9, 1.29, 0.45, 0.36], [1.5, 1.22, 0.38, 0.33], [2.4, 1.06, 0.26, 0.26], [3.4, 0.90, 0.13, 0.16], [4.2, 0.84, 0.02, 0.02]]
    };
}

function demo_car_parts() {
    var P = {}, R = demo_car_rings();
    P.car = demo_model(method({ R: R }, function(b) {
        var s, i;
        demo_hull(b, R.body, 2.5, function(u, v) { return abs(dcos(u * 360)) < 0.13 && dsin(u * 360) > 0 ? #e8e4dc : CAR_RED; }, 0, 0, 72);
        demo_hull(b, R.back, 2, function(u, v) { return abs(dcos(u * 360)) < 0.30 && dsin(u * 360) > 0 ? #e8e4dc : CAR_RED; }, 0, 0, 40, 30);
        for (s = -1; s <= 1; s += 2) {
            demo_hull(b, R.front, 2.2, CAR_RED, 0, s * 0.93, 40, 44);
            demo_hull(b, R.rear, 2.2, CAR_RED, 0, s * 0.92, 40, 44);
            // lamps, pipes, the wheel arches' inside
            demo_ball(b, -3.84, s * 0.95, 0.66, 0.135, 0.135, #fff4dc, 8, 0, 24);
            demo_pole(b, -3.88, s * 0.95, 0.66, -3.55, s * 0.95, 0.66, 0.150, 0.18, #d8dce4, 1, 0, 28);
            for (i = 0; i < 4; i++) demo_pole(b, -0.9 + i * 0.16, s * 1.02, 0.62, -0.62 + i * 0.16, s * 1.19, 0.36, 0.045, 0.045, #d8dce4, 1, 0, 10);
            demo_pole(b, -0.70, s * 1.19, 0.35, 3.3, s * 1.10, 0.40, 0.060, 0.060, #d8dce4, 1, 0, 12);
            demo_ball(b, 4.40, s * 0.12, 0.90, 0.07, 0.05, #ff2010, 8, 0, 10);
        }
        // the mouth, a mirror on the door, the tail's fin
        demo_patch(b, 30, 2, function(u, v) { return [-4.40 + 0.05 * v, dcos(u * 360) * 0.36 * v, 0.58 + dsin(u * 360) * 0.115 * v]; }, #08090c, 4);
        for (i = -3; i <= 3; i++) demo_pole(b, -4.43, i * 0.09, 0.48, -4.43, i * 0.09, 0.68, 0.012, 0.012, #d8dce4, 1, 0, 6);
        demo_hull(b, [[2.5, 1.10, 0.01, 0.02], [3.0, 1.18, 0.035, 0.22], [3.6, 1.26, 0.04, 0.42], [4.2, 1.34, 0.035, 0.52], [4.65, 1.42, 0.02, 0.44], [4.75, 1.46, 0.005, 0.36]], 3, CAR_RED, 0, 0, 24, 30);
    }));
    P.glass = demo_model(method({ R: R }, function(b) {
        demo_hull(b, R.glass, 2.1, #101418, 3, 0, 40, 30);
        for (var i = 0; i < 2; i++) demo_patch(b, 24, 1, method({ i: i }, function(u, v) { var px = i == 0 ? -0.62 : 0.25, w = i == 0 ? 0.525 : 0.555, h = i == 0 ? 0.300 : 0.375; return [px + v * 0.05, dcos(u * 180) * w, (i == 0 ? 1.28 : 1.325) + dsin(u * 180) * h]; }), #d8dce4, 1);
    }));
    P.wheel = demo_model(function(b) {
        demo_patch(b, 40, 6, function(u, v) { var r = 0.07 + 0.43 * v, k = v > 0.82 ? 0.02 : 0.05 * (1 - v); return [dcos(u * 360) * r, 0.10 + k, dsin(u * 360) * r]; }, c_white, 5);
        demo_patch(b, 40, 1, function(u, v) { return [dcos(u * 360) * 0.50, 0.12 - v * 0.34, dsin(u * 360) * 0.50]; }, #101012, 2);
        demo_ball(b, 0, 0.13, 0, 0.075, 0.075, #e8c048, 1, 0, 12);
    });
    // its hinge is at 0, it lies to the front
    P.brake = demo_model(function(b) {
        demo_patch(b, 2, 2, function(u, v) { return [-1.15 * v, (u - 0.5) * 1.5, 0.02]; }, CAR_RED, 0);
        demo_patch(b, 2, 2, function(u, v) { return [-1.15 * v, (u - 0.5) * 1.5, -0.03]; }, function(u, v) { return (floor(u * 5.99) + floor(v * 3.99)) mod 2 == 0 ? #f4f0e8 : #e0dcd4; }, 4);
        demo_box(b, -1.17, -0.75, -0.03, -1.13, 0.75, 0.02, #c8ccd4, 1);
        demo_pole(b, -0.55, 0.4, -0.04, -0.10, 0.4, -0.30, 0.03, 0.03, #d8dce4, 1);
        demo_pole(b, -0.55, -0.4, -0.04, -0.10, -0.4, -0.30, 0.03, 0.03, #d8dce4, 1);
    });
    P.room = demo_model(function(b) {
        demo_patch(b, 1, 1, function(u, v) { return [-30 + u * 60, -5.5, -1 + v * 20]; }, c_white, 7);
        // lamps along the wall, and the comb that the smoke comes from
        for (var i = 0; i < 3; i++) demo_box(b, -30, -5.45, 0.02 + i * 2.35, 30, -5.35, 0.07 + i * 2.35, #4080c8, 8, i == 0 ? 0.55 : 0.28);
        demo_hull(b, [[-6.55, 2, 0.01, 2.2], [-6.50, 2, 0.05, 2.2], [-6.38, 2, 0.07, 2.2], [-6.15, 2, 0.03, 2.2], [-6.05, 2, 0.005, 2.2]], 30, #8890a0, 1, 0, 40, 12);
        for (i = 0; i < 12; i++) demo_pole(b, -6.10, 0, 0.20 + i * 0.30, -5.85, 0, 0.20 + i * 0.30, 0.045, 0.030, #e0e4ec, 1, 0, 10);
    });
    P.floor_ = demo_model(function(b) { demo_patch(b, 1, 1, function(u, v) { return [-30 + u * 60, -6 + v * 20, 0]; }, c_white, 6); });
    return P;
}

function PageTunnel() : DemoScene() constructor {
    film_seconds = 12; shot_frames = 260;
    parts = demo_car_parts();
    rings = demo_car_rings();
    fluid = fluids_create(0, 0, 1600, 600, { cell: 4, fine: 4, open: ["left", "right"], passes: 30 });
    fluids_preset(fluid, "smoke");
    with (fluid) { swirl = 2; lift = 0; weight = 0; calm = 1; rough = 0; fade_seconds = 3; solid = 0.15; shade = 0.02; sharp = 1; light_direction = 100; dark_colour = #a0a8b8; }
    brake = 0; want = 0; angle = 0; spin = 0; first = true; colours = [];
    for (var i = 0; i < 12; i++) array_push(colours, make_colour_hsv((138 - i * 14 + 510) mod 255, i < 2 ? 120 : 165, 255));
    if (film) repeat (260) blow(1 / 60);
    if (!film) demo_button(1000, 660, 260, "Air brake", method(self, function() { want = 1 - want; }), method(self, function() { return want == 1; }));
    static fx = function(x) { return (x - TUNNEL_LEFT) * 100; };
    static fz = function(z) { return (TUNNEL_TOP - z) * 100; };
    static side = function(rows) {
        draw_primitive_begin(pr_trianglestrip);
        for (var i = 0; i <= 40; i++) { var v = i / 40, px = fx(demo_curve(rows, v, 0)), m = demo_curve(rows, v, 1), h = max(0, demo_curve(rows, v, 3)); draw_vertex(px, fz(m + h)); draw_vertex(px, fz(m - h)); }
        draw_primitive_end();
    };
    static draw_walls = function() {
        draw_set_colour(c_white);
        draw_rectangle(-50, fz(0), 1700, 700, false);
        side(rings.body); side(rings.front); side(rings.rear); side(rings.glass); side(rings.back);
        draw_circle(fx(-2.75), fz(0.5), 50, false); draw_circle(fx(2.45), fz(0.5), 50, false);
        draw_triangle(fx(2.9), fz(1.0), fx(4.7), fz(1.85), fx(4.7), fz(0.9), false);
        draw_line_width(fx(2.45), fz(1.28), fx(2.45 - 1.15 * dcos(angle)), fz(1.28 + 1.15 * dsin(angle)), 12);
    };
    static blow = function(dt) {
        var i, a;
        brake = clamp(brake + (want ? dt / 0.45 : -dt / 0.8), 0, 1);
        a = 4 + 72 * smooth(0, 1, brake);
        if (a != angle || first) { angle = a; first = false; fluids_set_walls(fluid, method(self, function() { draw_walls(); })); }
        spin += dt * 1400;
        for (i = 0; i < 9; i++) fluids_add(fluid, 30, 34 + i * 66, 60, { vx: 760, vy: 0, push: 0.5 });
        // four puffs in each step, or a line would be a row of dots
        for (i = 0; i < 48; i++) fluids_add(fluid, fx(-5.84) + (i mod 4) * 3.2, fz(0.20 + (i div 4) * 0.30), 7, { colour: colours[i div 4], amount: 0.95 });
        fluids_update(fluid, dt);
    };
    static step = function(dt) {
        t += dt;
        if (film) want = t > 5.2 ? 1 : 0;
        blow(dt);
        if (film) orbit = lerp(-24, 20, smooth(1, 13, t)); else look_around(40);
        var far = film ? lerp(9.6, 11.2, smooth(2, 12, t)) : 11.5;
        eye = [0.2 + far * dsin(orbit), far * dcos(orbit), film ? lerp(1.5, 2.5, smooth(2, 12, t)) : 2.3];
        at = [film ? lerp(-1.3, 0.5, smooth(1.5, 9, t)) : 0, 0, film ? lerp(1.15, 1.45, smooth(2, 10, t)) : 1.5]; fov = 36;
    };
    static part = function(p, m, mirror) {
        if (mirror) m = matrix_multiply(m, [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1]);
        matrix_set(matrix_world, m);
        vertex_submit(p, pr_trianglelist, -1);
    };
    static models = function(mirror) {
        var S = shd_demo_studio, one = matrix_build_identity(), i, s, c, n;
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_eye"), eye[0], eye[1], eye[2]);
        shader_set_uniform_f(shader_get_uniform(S, "u_wheel"), -2.75, 2.45, 0.5, 0.58);
        shader_set_uniform_f(shader_get_uniform(S, "u_look"), 1, mirror ? 1 : 0, t, 0);
        part(parts.room, one, mirror);
        part(parts.car, one, mirror);
        part(parts.glass, one, mirror);
        part(parts.brake, demo_place(2.45, 1.28, -angle), mirror);
        for (i = 0; i < 2; i++) for (s = -1; s <= 1; s += 2) {
            c = dcos(spin); n = dsin(spin);
            part(parts.wheel, [c, 0, n, 0, 0, s, 0, 0, -n, 0, c, 0, i == 0 ? -2.75 : 2.45, s * 1.06, 0.5, 1], mirror);
        }
        shader_reset();
    };
    static smoke_plane = function(mirror) {
        gpu_set_zwriteenable(false);
        matrix_set(matrix_world, [0.01, 0, 0, 0, 0, 0, mirror ? 0.01 : -0.01, 0, 0, 1, 0, 0, TUNNEL_LEFT, 0, mirror ? -TUNNEL_TOP : TUNNEL_TOP, 1]);
        fluids_draw(fluid, 0, 0, 1, 1, c_white, 0.95);
        gpu_set_zwriteenable(true);
    };
    static draw = function() {
        begin_view(true, #04060a);
        // the mirror in the floor, the floor over it, then the real things
        models(true);
        smoke_plane(true);
        gpu_set_ztestenable(false);
        gpu_set_blendenable(true);
        gpu_set_blendmode(bm_normal);
        var S = shd_demo_studio;
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_eye"), eye[0], eye[1], eye[2]);
        shader_set_uniform_f(shader_get_uniform(S, "u_look"), 1, 0, t, 0);
        part(parts.floor_, matrix_build_identity(), false);
        shader_reset();
        gpu_set_ztestenable(true);
        gpu_set_blendenable(false);
        draw_clear_depth(1);
        models(false);
        smoke_plane(false);
        end_view(0.35, 0.85, 1.08, 0.8);
    };
    static gui = function() { demo_text(210, 24, "Drag to look around", 17, #d0dce8); };
    static clean = function() { free_all(parts, []); fluids_destroy(fluid); };
}
