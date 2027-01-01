// A tower of glasses. A drink is poured into the one at the top and runs over into all others: GameMaker's physics particles, drawn as one liquid.

#macro TOWER_LEFT (-6.4)
#macro TOWER_TOP 8.4

/// Half of a glass seen from the side: [how far from its middle, how high].
function demo_glass_line() { return [[0.43, 0.0], [0.42, 0.018], [0.20, 0.045], [0.055, 0.10], [0.042, 0.30], [0.050, 0.52], [0.16, 0.60], [0.42, 0.68], [0.64, 0.80], [0.745, 0.95], [0.775, 1.12]]; }

function PageTower() : DemoScene() constructor {
    film_seconds = 20; shot_frames = 720;
    rows = 4; gap = 1.60; high = 1.15; line = demo_glass_line();
    parts = {};
    parts.glass = demo_model(method({ line: line }, function(b) { demo_patch(b, 56, 44, method({ line: line }, function(u, v) { var r = max(0.001, demo_curve(line, v, 0)), z = demo_curve(line, v, 1); return [dcos(u * 360) * r, dsin(u * 360) * r, z]; }), c_white, 0); }));
    parts.table = demo_model(function(b) { demo_patch(b, 1, 1, function(u, v) { return [-20 + u * 40, -9 + v * 22, 0]; }, c_white, 4); });
    parts.bottle = demo_model(function(b) {
        // its mouth is at 0, its body goes up along z
        var outline = [[0.13, 0], [0.155, 0.03], [0.155, 0.10], [0.135, 0.12], [0.145, 0.60], [0.18, 0.95], [0.34, 1.35], [0.44, 1.75], [0.45, 2.3], [0.45, 3.3], [0.40, 3.42], [0.0, 3.40]];
        demo_patch(b, 40, 50, method({ outline: outline }, function(u, v) { var r = max(0.001, demo_curve(outline, v, 0)); return [dcos(u * 360) * r, dsin(u * 360) * r, demo_curve(outline, v, 1)]; }), #0c3818, 1);
        demo_patch(b, 40, 12, function(u, v) { var z = 0.13 + v * 0.85, r = (z < 0.6 ? 0.150 : lerp(0.150, 0.200, (z - 0.6) / 0.38)) + 0.004; return [dcos(u * 360) * r, dsin(u * 360) * r, z]; }, #e8b850, 2);
        demo_patch(b, 40, 1, function(u, v) { return [dcos(u * 360) * 0.457, dsin(u * 360) * 0.457, 2.05 + v * 0.85]; }, function(u, v) { return #f0e4c8; }, 3);
        demo_patch(b, 40, 1, function(u, v) { return [dcos(u * 360) * 0.460, dsin(u * 360) * 0.460, 2.12 + v * 0.05]; }, #d8a840, 2);
        demo_patch(b, 40, 1, function(u, v) { return [dcos(u * 360) * 0.460, dsin(u * 360) * 0.460, 2.78 + v * 0.05]; }, #d8a840, 2);
    });
    glasses = []; bodies = [];
    var i, j, k, p, q;
    for (i = 0; i < rows; i++) for (j = 0; j < rows - i; j++) array_push(glasses, [(j - (rows - i - 1) / 2) * gap, i * high]);
    liquid = fluids_liquid_create(0, 0, 1280, 840, 1.5);
    liquid.clear = 0.12; liquid.depth = 0.25; liquid.rim = 0.8; liquid.edge = 0.34; liquid.light_direction = 120;
    near = [-1, -1]; flat_ = -1; pouring = true; count = 0;
    physics_world_create(1 / 32);
    physics_world_gravity(0, 15);
    physics_world_update_iterations(10);
    physics_particle_set_radius(5.2);
    physics_particle_set_density(1);
    physics_particle_set_damping(1.4);
    physics_particle_set_max_count(4200);
    drop = fluids_liquid_drop();
    data = buffer_create(16, buffer_grow, 1); places = []; sheet = -1;
    static fx = function(x) { return (x - TOWER_LEFT) * 100; };
    static fz = function(z) { return (TOWER_TOP - z) * 100; };
    static wall = function(x1, z1, x2, z2, thick) {
        var a = instance_create_depth(fx((x1 + x2) / 2), fz((z1 + z2) / 2), 0, obj_wall), f = physics_fixture_create();
        physics_fixture_set_box_shape(f, point_distance(x1, z1, x2, z2) * 50 + 2, thick / 2);
        physics_fixture_set_density(f, 0); physics_fixture_set_friction(f, 0.05); physics_fixture_bind(f, a); physics_fixture_delete(f);
        with (a) phy_rotation = darctan2(z1 - z2, x2 - x1);
        array_push(bodies, a);
    };
    for (i = 0; i < array_length(glasses); i++) {
        p = glasses[i];
        for (j = -1; j <= 1; j += 2) for (k = 6; k < 10; k++) wall(p[0] + j * line[k][0], p[1] + line[k][1], p[0] + j * line[k + 1][0], p[1] + line[k + 1][1], 5);
        wall(p[0] - 0.18, p[1] + 0.60, p[0] + 0.18, p[1] + 0.60, 7);
        wall(p[0] - 0.42, p[1] + 0.02, p[0] + 0.42, p[1] + 0.02, 4);
    }
    wall(-20, -0.06, 20, -0.06, 12);
    if (!film) demo_button(1000, 660, 260, "Pour", method(self, function() { pouring = !pouring; }), method(self, function() { return pouring; }));
    static tint = function(k) {
        static list = [ #e81878, #ff3c5c, #ff7030, #ffa828, #ffd850, #fff0a0];
        k = clamp(k, 0, 0.999) * 5;
        return merge_colour(list[floor(k)], list[floor(k) + 1], frac(k));
    };
    static step = function(dt) {
        var i, k;
        t += dt;
        if (pouring && physics_particle_count() < 4100) {
            k = tint(count / 1500);
            for (i = 0; i < 2; i++) { physics_particle_create(phy_particle_flag_water | phy_particle_flag_viscous | phy_particle_flag_colourmixing, fx(0.0) + (i - 0.5) * 8 + random_range(-0.5, 0.5), fz(6.05), random_range(-4, 4), 400, k, 1, 1); count++; }
        }
        physics_particle_delete_region_box(-1000, 400, 800, 3000);
        physics_particle_delete_region_box(2280, 400, 800, 3000);
        if (film) orbit = lerp(-15, 15, smooth(0, 20, t)); else look_around(25);
        var c = film ? smooth(6, 15, t) : 1, far = lerp(5.8, 9.6, c);
        eye = [far * dsin(orbit), far * dcos(orbit), lerp(5.0, 3.3, c)];
        at = [0, 0, lerp(4.75, 2.95, c)]; fov = 38;
    };
    static models = function(mirror, half) {
        var S = shd_demo_glass, i, p, m = mirror ? -1 : 1, a = -62;
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_eye"), eye[0], eye[1], eye[2]);
        shader_set_uniform_f(shader_get_uniform(S, "u_look"), half, mirror ? 1 : 0, 0, 0);
        shader_set_uniform_f(shader_get_uniform(S, "u_place"), TOWER_LEFT, TOWER_TOP, 1 / 12.8, 1 / 8.4);
        texture_set_stage(shader_get_sampler_index(S, "u_near_map"), surface_get_texture(near[1]));
        if (half >= 0 && !mirror) {
            gpu_set_blendenable(false); gpu_set_zwriteenable(true);
            matrix_set(matrix_world, [dcos(a), 0, dsin(a), 0, 0, 1, 0, 0, -dsin(a), 0, dcos(a), 0, -0.06, 0, 6.13, 1]);
            if (half > 0) { shader_set_uniform_f(shader_get_uniform(S, "u_look"), 0, 0, 0, 0); vertex_submit(parts.bottle, pr_trianglelist, -1); shader_set_uniform_f(shader_get_uniform(S, "u_look"), half, 0, 0, 0); }
        }
        gpu_set_zwriteenable(false); gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        for (i = 0; i < array_length(glasses); i++) {
            p = glasses[i];
            matrix_set(matrix_world, [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, m, 0, p[0], 0, p[1] * m, 1]);
            vertex_submit(parts.glass, pr_trianglelist, -1);
        }
        shader_reset();
    };
    /// every drop in its own colour: GameMaker mixes the colours of drops that touch
    static drops = function() {
        var i, n = physics_particle_count(), px, py, c;
        if (n < 1) return;
        buffer_seek(data, buffer_seek_start, 0);
        physics_particle_get_data(data, phy_particle_data_flag_position | phy_particle_data_flag_colour);
        buffer_seek(data, buffer_seek_start, 0);
        for (i = 0; i < n; i++) {
            px = buffer_read(data, buffer_f32); py = buffer_read(data, buffer_f32); c = buffer_read(data, buffer_u32);
            // red and blue change places
            draw_sprite_ext(drop, 0, px, py, 0.48, 0.48, 0, ((c & 255) << 16) | (c & $ff00) | ((c >> 16) & 255), 1);
        }
    };
    static plane = function(mirror) {
        matrix_set(matrix_world, [0.01, 0, 0, 0, 0, 0, mirror ? 0.01 : -0.01, 0, 0, 1, 0, 0, TOWER_LEFT, 0, mirror ? -TOWER_TOP : TOWER_TOP, 1]);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        draw_surface_stretched(sheet, 0, 0, 1280, 840);
    };
    static draw = function() {
        var S = shd_demo_party;
        gpu_push_state();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false); gpu_set_cullmode(cull_noculling); gpu_set_tex_filter(true); gpu_set_tex_repeat(false);
        // the liquid once, flat; then it is used for the glasses, the table's mirror and the light
        sheet = canvas(sheet, 1920, 1260);
        surface_set_target(sheet);
        draw_clear_alpha(c_black, 0);
        matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1.5, 1.5, 1));
        fluids_liquid_draw(liquid, method(self, drops));
        matrix_set(matrix_world, matrix_build_identity());
        surface_reset_target();
        flat_ = canvas(flat_, 320, 210);
        surface_set_target(flat_);
        draw_clear(c_black);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        draw_surface_stretched(sheet, 0, 0, 320, 210);
        surface_reset_target();
        gpu_set_blendenable(false);
        blur(flat_, near, 160, 105, 1.4, 0);
        gpu_pop_state();
        begin_view(false);
        gpu_set_blendenable(false);
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_how"), t, -orbit * 0.06, 0, 0);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_texture(0, 0, 0, 0); draw_vertex_texture(DEMO_W, 0, 1, 0); draw_vertex_texture(0, DEMO_H, 0, 1); draw_vertex_texture(DEMO_W, DEMO_H, 1, 1);
        draw_primitive_end();
        shader_reset();
        var up = (os_type == os_windows && os_browser == browser_not_a_browser) ? 1 : -1;
        matrix_set(matrix_view, matrix_build_lookat(eye[0], eye[1], eye[2], at[0], at[1], at[2], 0, 0, 1));
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(up * fov, up * DEMO_W / DEMO_H, 0.1, 200));
        gpu_set_ztestenable(true);
        // in the table's mirror, the table, then the real ones: the back of the glasses, what is in them, their front
        models(true, 0);
        plane(true);
        shader_set(shd_demo_glass);
        shader_set_uniform_f(shader_get_uniform(shd_demo_glass, "u_look"), 0, 0, 0, 0);
        gpu_set_blendmode(bm_normal);
        matrix_set(matrix_world, matrix_build_identity());
        vertex_submit(parts.table, pr_trianglelist, -1);
        shader_reset();
        models(false, -1);
        plane(false);
        models(false, 1);
        end_view(0.45, 0.72, 1.06, 0.75);
    };
    static gui = function() { demo_text(210, 24, "Drag to look around", 17, #f0e0d0); demo_text(24, 680, string(physics_particle_count()) + " drops", 17, #f0e0d0); };
    static clean = function() {
        for (var i = 0; i < array_length(bodies); i++) instance_destroy(bodies[i]);
        physics_particle_delete_region_box(640, 360, 9000, 9000);
        free_all(parts, [near[0], near[1], flat_, sheet]);
        buffer_delete(data);
        fluids_liquid_destroy(liquid);
    };
}
