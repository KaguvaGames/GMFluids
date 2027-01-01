// Crates that catch fire from each other: each one asks the fluid how hot it is around it. Water (GameMaker's physics particles) puts them out.
// The hall, its light and its shader are those of the dragon.

function PageBlaze() : DemoScene() constructor {
    film_seconds = 13; shot_frames = 330;
    parts = demo_hall_parts(true);
    parts.crate = demo_model(function(b) {
        // 1 x 1 x 1, standing on 0
        var i, s, k = #a87440, d = #8a5c30;
        demo_box(b, -0.46, -0.46, 0.04, 0.46, 0.46, 0.96, #7c5028, 10, 0);
        for (i = 0; i < 4; i++) for (s = -1; s <= 1; s += 2) {
            demo_box(b, -0.46, min(s * 0.46, s * 0.485), 0.065 + i * 0.225, 0.46, max(s * 0.46, s * 0.485), 0.265 + i * 0.225, i mod 2 == 0 ? k : d, 10, 0);
            demo_box(b, min(s * 0.46, s * 0.485), -0.46, 0.065 + i * 0.225, max(s * 0.46, s * 0.485), 0.46, 0.265 + i * 0.225, i mod 2 == 0 ? k : d, 10, 2);
        }
        for (i = 0; i < 4; i++) demo_box(b, -0.46 + i * 0.235, -0.46, 0.96, -0.25 + i * 0.235, 0.46, 0.985, i mod 2 == 0 ? k : d, 10, 2);
        for (s = -1; s <= 1; s += 2) {
            for (i = -1; i <= 1; i += 2) {
                demo_box(b, i * 0.5 - 0.07 * (i > 0), s * 0.5 - 0.07 * (s > 0), 0, i * 0.5 + 0.07 * (i < 0), s * 0.5 + 0.07 * (s < 0), 1, #b88450, 10, 1);
                demo_box(b, -0.5, s * 0.5 - 0.05 * (s > 0), i < 0 ? 0 : 0.88, 0.5, s * 0.5 + 0.05 * (s < 0), i < 0 ? 0.12 : 1, #b88450, 10, 0);
                demo_box(b, s * 0.5 - 0.05 * (s > 0), -0.5, i < 0 ? 0 : 0.88, s * 0.5 + 0.05 * (s < 0), 0.5, i < 0 ? 0.12 : 1, #b88450, 10, 2);
            }
            // a board across
            demo_patch(b, 1, 1, method({ s: s }, function(u, v) { return [lerp(-0.43, 0.43, u) - (v - 0.5) * 0.085, s * 0.505, lerp(0.12, 0.88, u) + (v - 0.5) * 0.085]; }), #b07c48, 10, 0);
        }
    });
    parts.barrel = demo_model(function(b) {
        demo_patch(b, 32, 10, function(u, v) { var r = 0.40 + 0.10 * dsin(v * 180); return [dcos(u * 360) * r, dsin(u * 360) * r, v * 1.25]; }, function(u, v) { return floor(u * 16) mod 2 == 0 ? #a06c38 : #86582c; }, 10, 1);
        demo_patch(b, 32, 1, function(u, v) { return [dcos(u * 360) * 0.40 * v, dsin(u * 360) * 0.40 * v, 1.22]; }, #7c5028, 10, 0);
        for (var i = 0; i < 3; i++) demo_patch(b, 32, 1, method({ z: [0.14, 0.60, 1.06][i], r: [0.455, 0.505, 0.455][i] }, function(u, v) { return [dcos(u * 360) * r, dsin(u * 360) * r, z + v * 0.07]; }), #707884, 6);
    });
    parts.tub = demo_model(function(b) {
        // hangs from 0
        demo_patch(b, 28, 4, function(u, v) { var r = 0.62 + 0.18 * v; return [dcos(u * 360) * r, dsin(u * 360) * r, -0.9 + v * 0.95]; }, function(u, v) { return floor(u * 14) mod 2 == 0 ? #a87440 : #8a5c30; }, 10, 1);
        demo_patch(b, 28, 1, function(u, v) { return [dcos(u * 360) * 0.62 * v, dsin(u * 360) * 0.62 * v, -0.88]; }, #7c5028, 10, 0);
        for (var i = 0; i < 2; i++) demo_patch(b, 28, 1, method({ i: i }, function(u, v) { var r = (i == 0 ? 0.67 : 0.79); return [dcos(u * 360) * r, dsin(u * 360) * r, (i == 0 ? -0.72 : -0.14) + v * 0.09]; }), #707884, 6);
    });
    parts.rope = demo_model(function(b) { for (var s = -1; s <= 1; s += 2) demo_pole(b, 0, s * 0.80, 0, 0, s * 0.10, 2.9, 0.030, 0.030, #b09868, 0, 0, 8); demo_pole(b, 0, 0, 2.9, 0, 0, 6, 0.035, 0.035, #b09868, 0, 0, 8); });
    parts.torch = demo_model(function(b) { demo_pole(b, -0.75, 0, 0, 0.30, 0, 0, 0.055, 0.085, #6c4424, 10, 0, 12); demo_pole(b, 0.22, 0, 0, 0.52, 0, 0, 0.12, 0.15, #2c2420, 0, 0, 12); });
    fluid = fluids_create(0, 0, 1900, 1000, { cell: 7, open: ["top", "left", "right"], passes: 20 });
    fluids_preset(fluid, "fire");
    with (fluid) { smoke = 2.4; lift = 330; swirl = 13; rough = 800; cool = 0.75; cool_hot = 2.6; fade_seconds = 2.6; weight = -34; colour_smoke = #4c4644; light_colour = #c8d4f0; dark_colour = #586078; light_direction = 70; brightness = 1.25; calm = 0.5; wind_x = 330; }
    fluids_set_walls(fluid, function() { draw_rectangle(-50, 960, 1950, 1100, false); });
    liquid = fluids_liquid_create(0, 0, 1900, 1000, 1);
    liquid.clear = 0.52; liquid.rim = 1; liquid.depth = 0.15; liquid.edge = 0.40;
    drop = fluids_liquid_drop();
    data = buffer_create(16, buffer_grow, 1);
    near = [-1, -1]; wide = [-1, -1]; fire = -1; lit = 0; tick = 0; flash = [0, 0];
    // x, z, size, turned a little
    crates = [];
    bodies = [];
    static crate = function(x, z, s, turn, kind) { array_push(crates, { x: x, z: z, s: s, turn: turn, kind: kind, warm: 0, fire: 0, burnt: 0, wet: 0, steam: 0 }); };
    crate(-4.3, 0, 1.5, 4, "crate"); crate(-2.6, 0, 1.5, -5, "crate"); crate(-0.9, 0, 1.5, 3, "crate");
    crate(-3.5, 1.5, 1.5, -6, "crate"); crate(-1.7, 1.5, 1.5, 5, "crate"); crate(-2.6, 3.0, 1.35, 8, "crate");
    crate(0.75, 0, 1.2, 0, "barrel"); crate(2.3, 0, 1.5, -4, "crate"); crate(4.0, 0, 1.5, 6, "crate"); crate(3.1, 1.5, 1.4, -8, "crate");
    tubs = [{ x: -4.1, turn: 0, left: 0, at: 6.6 }, { x: -1.0, turn: 0, left: 0, at: 7.0 }, { x: 2.5, turn: 0, left: 0, at: 7.4 }];
    clock = 0; torch = [-9, 5, 0];
    physics_world_create(1 / 32);
    physics_world_gravity(0, 26);
    physics_world_update_iterations(8);
    physics_particle_set_radius(5);
    physics_particle_set_density(1);
    physics_particle_set_damping(0.3);
    physics_particle_set_max_count(4200);
    static body = function(x, y, w, h) {
        var a = instance_create_depth(x, y, 0, obj_wall), f = physics_fixture_create();
        physics_fixture_set_box_shape(f, w / 2, h / 2); physics_fixture_set_density(f, 0); physics_fixture_set_friction(f, 0.1); physics_fixture_bind(f, a); physics_fixture_delete(f);
        array_push(bodies, a);
    };
    static fx = function(x) { return (x - HALL_LEFT) / HALL_SCALE; };
    static fz = function(z) { return (HALL_TOP - z) / HALL_SCALE; };
    var i, c;
    for (i = 0; i < 10; i++) { c = crates[i]; body(fx(c.x), fz(c.z + c.s / 2), c.s * 98, c.s * 98); }
    body(950, 985, 4000, 50);
    if (!film) {
        demo_button(1060, 660, 200, "Water", method(self, function() { for (var i = 0; i < 3; i++) { tubs[i].at = clock + i * 0.35; tubs[i].left = 0; } }));
        demo_button(840, 660, 200, "New crates", method(self, function() { fresh(); }));
    }
    static fresh = function() {
        for (var i = 0; i < 10; i++) { var c = crates[i]; c.warm = 0; c.fire = 0; c.burnt = 0; c.wet = 0; c.steam = 0; }
        for (i = 0; i < 3; i++) { tubs[i].at = film ? 6.9 + i * 0.3 : 1000000; tubs[i].turn = 0; tubs[i].left = 0; }
        clock = 0;
        physics_particle_delete_region_box(950, 500, 9000, 9000);
    };
    fresh();
    static step = function(dt) {
        var D = global.demo, i, j, k, c, h, w, n, q, u, b, count;
        t += dt; clock += dt; tick++;
        // ---- a torch flies in
        k = clamp(clock / 0.85, 0, 1);
        torch = [lerp(-9.5, -4.55, k), lerp(4.6, 1.72, k) + 3.0 * k * (1 - k), k < 1 ? 150 - 560 * k : -50 + 0 * k];
        torch[2] = k < 1 ? lerp(330, -20, k) : -20;
        if (clock < 7.6) for (i = 0; i < 2; i++) fluids_add(fluid, fx(torch[0] + dcos(torch[2]) * (0.38 + i * 0.16)), fz(torch[1] + dsin(torch[2]) * (0.38 + i * 0.16)), 17, { heat: 0.8, vx: 0, vy: -90, push: 0.2 });
        // ---- the hand lights, too
        if (D.held && !D.over_ui) { q = pointed(0.9); fluids_add(fluid, fx(q[0]), fz(q[1]), 34, { heat: 0.9, vy: -120, push: 0.3 }); }
        // ---- who is hot enough to burn
        if (tick mod 4 == 0) fluids_sense(fluid);
        for (i = 0; i < 10; i++) {
            c = crates[i];
            h = 0;
            for (j = 0; j < 7; j++) h = max(h, fluids_get(fluid, fx(c.x + [0, -0.5, 0.5, -0.3, 0.3, 0, -0.5][j] * c.s), fz(c.z + [0.5, 0.35, 0.35, 0.9, 0.9, 1.15, 0.8][j] * c.s)).heat);
            // a burning neighbour warms it a little
            for (j = 0; j < 10; j++) if (j != i && crates[j].fire > 0.5 && point_distance(c.x, c.z, crates[j].x, crates[j].z) < 1.95) h += 0.10;
            if (c.fire <= 0 && c.wet <= 0) c.warm = clamp(c.warm + (h > 0.05 ? 0.15 + h * 3.2 : -0.3) * dt, 0, 1);
            if (c.warm >= 1 && c.wet < 1) c.fire = min(1, c.fire + dt * 0.9);
            if (c.wet >= 1) { if (c.fire > 0) { c.steam = 1; c.fire = 0; c.warm = 0; } }
            c.burnt = clamp(c.burnt + c.fire * dt * 0.28, 0, 1);
            if (c.fire > 0) for (j = -1; j <= 1; j++) {
                k = 0.5 + 0.5 * dsin(t * 310 + i * 77 + j * 130);
                fluids_add(fluid, fx(c.x + j * 0.36 * c.s + 0.05 * dsin(t * 500 + i * 50)), fz(c.z + (j == 0 ? 0.72 : 0.38) * c.s), (22 + 12 * k) * c.s / 1.5, { heat: (0.50 + 0.26 * k) * c.fire, vx: 0, vy: -130, push: 0.16 });
            }
            if (c.steam > 0) {
                fluids_add(fluid, fx(c.x + 0.3 * c.s * dsin(t * 400 + i * 90)), fz(c.z + 0.9 * c.s), 40, { colour: #b8c4d4, amount: 0.55 * c.steam, vx: 0, vy: -170, push: 0.2 });
                c.steam = max(0, c.steam - dt * 0.55);
            }
        }
        // ---- water
        for (i = 0; i < 3; i++) {
            u = tubs[i];
            k = clock - u.at;
            u.turn = k > 0 ? (118 + 10 * dsin(k * 300) * exp(-k * 1.5)) * smooth(0, 0.7, k) * (1 - smooth(4.0, 5.2, k)) : 2.5 * dsin(t * 70 + i * 70);
            if (k > 0.30 && u.left < 1150 && physics_particle_count() < 4100 && tick mod 2 == 0) {
                // the stream swings over the crates
                n = 8 * dsin(k * 120 + 40);
                for (j = 0; j < 11; j++) {
                    w = 0.085 * (j - 5);
                    physics_particle_create(phy_particle_flag_water, fx(u.x + 0.55 + w + random_range(-0.04, 0.04)), fz(6.75 + random_range(-0.13, 0.13)), (n + w * 2) * 32 + random_range(-30, 30), 420, c_white, 1, 1);
                    u.left++;
                }
            }
        }
        count = physics_particle_count();
        if (tick mod 3 == 0 && count > 0) {
            buffer_seek(data, buffer_seek_start, 0);
            physics_particle_get_data(data, phy_particle_data_flag_position);
            buffer_seek(data, buffer_seek_start, 0);
            var hits = array_create(10, 0);
            for (j = 0; j < count; j++) {
                q = buffer_read(data, buffer_f32); w = buffer_read(data, buffer_f32);
                for (i = 0; i < 10; i++) { c = crates[i]; if (abs(q - fx(c.x)) < c.s * 50 + 16 && abs(w - fz(c.z + c.s / 2)) < c.s * 50 + 16) { hits[i]++; break; } }
            }
            for (i = 0; i < 10; i++) if (hits[i] > 9) crates[i].wet = min(1, crates[i].wet + 0.07); else if (count < 50) crates[i].wet = max(0, crates[i].wet - 0.01);
        }
        // much steam cools the hall
        fluid.cool = lerp(fluid.cool, count > 200 ? 1.5 : 0.75, 1 - exp(-dt * 2));
        fluids_update(fluid, dt);
        // ---- the camera
        if (film) {
            k = smooth(0, 6.5, clock);
            orbit = lerp(-13, 9, smooth(0, 12.5, clock));
            var far = lerp(8.2, 11.4, k);
            eye = [lerp(-3.2, -0.6, k) + far * dsin(orbit), far * dcos(orbit), lerp(1.9, 3.0, k)];
            at = [lerp(-3.9, -0.5, k), 0, lerp(2.0, 3.0, k)]; fov = 45;
        }
        else { eye = [-0.4, 11.6, 3.1]; at = [-0.4, 0, 3.15]; fov = 45; }
    };
    static part = function(p, m, heat = 0, dark = 1) {
        shader_set_uniform_f(u_glow, heat, 1, t, 1);
        shader_set_uniform_f(u_tint, dark, dark * (0.9 + 0.1 * dark), dark * (0.85 + 0.15 * dark));
        matrix_set(matrix_world, m);
        vertex_submit(p, pr_trianglelist, -1);
    };
    static draw = function() {
        var S = shd_demo_model, i, c, m, n, k;
        gpu_push_state();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false); gpu_set_cullmode(cull_noculling); gpu_set_tex_filter(true); gpu_set_tex_repeat(false);
        // the fire alone, over black, blurred twice: that is the light
        fire = canvas(fire, 320, 168);
        surface_set_target(fire);
        draw_clear(c_black);
        fluids_draw(fluid, 0, 0, 320 / 1900, 168 / 1000);
        surface_reset_target();
        gpu_set_blendenable(false);
        blur(fire, near, 160, 84, 1.0, 0.18);
        blur(near[1], wide, 80, 42, 1.8, 0);
        gpu_pop_state();
        begin_view(true);
        u_glow = shader_get_uniform(S, "u_glow"); u_tint = shader_get_uniform(S, "u_tint");
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_eye"), eye[0], eye[1], eye[2]);
        shader_set_uniform_f(shader_get_uniform(S, "u_place"), HALL_LEFT, HALL_TOP, 1 / 19, 1 / 10);
        texture_set_stage(shader_get_sampler_index(S, "u_near_map"), surface_get_texture(near[1]));
        texture_set_stage(shader_get_sampler_index(S, "u_wide_map"), surface_get_texture(wide[1]));
        texture_set_stage(shader_get_sampler_index(S, "u_fire_map"), surface_get_texture(fire));
        part(parts.hall, matrix_build_identity());
        for (i = 0; i < 10; i++) {
            c = crates[i]; k = c.s; m = dcos(c.turn) * k; n = dsin(c.turn) * k;
            part(c.kind == "barrel" ? parts.barrel : parts.crate, [m, n, 0, 0, -n, m, 0, 0, 0, 0, k, 0, c.x, 0, c.z, 1], c.burnt * (0.25 + 0.75 * c.fire) * (1 - c.wet * 0.8), lerp(1.75, 0.20, c.burnt) * (1 - 0.25 * c.wet));
        }
        for (i = 0; i < 3; i++) { c = tubs[i]; part(parts.rope, demo_place(c.x, 6.9, 0, 1, 0.5)); part(parts.tub, demo_place(c.x, 6.9, -c.turn, 1, 0.5)); }
        if (clock < 30) part(parts.torch, demo_place(torch[0], torch[1], torch[2], 1, 0.75), 0, clock > 2 ? 0.5 : 1);
        shader_reset();
        // in front of the crates: fire, then water
        gpu_set_zwriteenable(false);
        m = [HALL_SCALE, 0, 0, 0, 0, 0, -HALL_SCALE, 0, 0, 1, 0, 0, HALL_LEFT, 0.85, HALL_TOP, 1];
        matrix_set(matrix_world, m);
        fluids_draw(fluid);
        if (physics_particle_count() > 0) {
            m[13] = 0.95;
            matrix_set(matrix_world, m);
            k = 0; for (i = 0; i < 10; i++) k += crates[i].fire;
            lit = lerp(lit, min(1, k / 7), 0.05);
            water = merge_colour(#4c94d8, #e0b890, lit * 0.45);
            fluids_liquid_draw(liquid, method(self, function() { physics_particle_draw_ext(phy_particle_flag_water, 1, drop, 0, 0.54, 0.54, 0, water, 1); }));
        }
        end_view(0.42, 0.80, 1.05, 0.7);
    };
    static gui = function() { demo_text(210, 24, "Hold a finger on a crate to light it", 17, #e8dcc8); };
    static clean = function() {
        free_all(parts, [near[0], near[1], wide[0], wide[1], fire]);
        for (var i = 0; i < array_length(bodies); i++) instance_destroy(bodies[i]);
        physics_particle_delete_region_box(950, 500, 9000, 9000);
        buffer_delete(data);
        fluids_liquid_destroy(liquid);
        fluids_destroy(fluid);
    };
}
