// What the larger scenes share: a picture with depth, its glow, and the last touch.

function DemoScene() : DemoPage() constructor {
    film = global.demo.film != "" || global.demo.testing;
    view = -1; glow = [-1, -1]; eye = [0, 11, 2]; at = [0, 0, 2]; fov = 40; t = 0; orbit = 0; last_x = 0;
    static smooth = function(a, b, v) { v = clamp((v - a) / (b - a), 0, 1); return v * v * (3 - 2 * v); };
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
    /// drawing goes to the picture from here on; in_space: with depth, seen from eye
    static begin_view = function(in_space, colour = c_black) {
        var w = surface_get_width(application_surface), h = surface_get_height(application_surface), up = (os_type == os_windows && os_browser == browser_not_a_browser) ? 1 : -1;
        gpu_push_state();
        gpu_set_ztestenable(false); gpu_set_zwriteenable(false); gpu_set_cullmode(cull_noculling); gpu_set_tex_filter(true); gpu_set_tex_repeat(false);
        view = canvas(view, w, h);
        surface_set_target(view);
        draw_clear(colour);
        if (in_space) {
            matrix_set(matrix_view, matrix_build_lookat(eye[0], eye[1], eye[2], at[0], at[1], at[2], 0, 0, 1));
            matrix_set(matrix_projection, matrix_build_projection_perspective_fov(up * fov, up * DEMO_W / DEMO_H, 0.1, 200));
            gpu_set_ztestenable(true); gpu_set_zwriteenable(true); gpu_set_blendenable(false);
        }
        else matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, w / DEMO_W, h / DEMO_H, 1));
    };
    /// the picture goes to the screen: how much glow, from which brightness on, contrast, darker corners
    static end_view = function(glow_much, glow_from, contrast, corners) {
        var S = shd_demo_post, w = surface_get_width(view), h = surface_get_height(view);
        matrix_set(matrix_world, matrix_build_identity());
        surface_reset_target();
        gpu_set_ztestenable(false); gpu_set_blendenable(false);
        demo_flat();
        blur(view, glow, w div 4, h div 4, 1.4, glow_from);
        demo_flat();
        shader_set(S);
        texture_set_stage(shader_get_sampler_index(S, "u_glow"), surface_get_texture(glow[1]));
        texture_set_stage(shader_get_sampler_index(S, "u_heat"), surface_get_texture(glow[1]));
        shader_set_uniform_f(shader_get_uniform(S, "u_grade"), glow_much, contrast, corners, t);
        shader_set_uniform_f(shader_get_uniform(S, "u_shake"), 0);
        draw_surface_stretched(view, 0, 0, DEMO_W, DEMO_H);
        shader_reset();
        gpu_pop_state();
    };
    /// the hand turns the camera
    static look_around = function(most) {
        var D = global.demo;
        if (D.held && !D.over_ui) orbit = clamp(orbit - (D.mx - last_x) * 0.12, -most, most);
        last_x = D.mx;
    };
    /// where the finger points to, on the upright plane at this y: [x, z]
    static pointed = function(y) {
        var D = global.demo, f = [at[0] - eye[0], at[1] - eye[1], at[2] - eye[2]], l = sqrt(f[0] * f[0] + f[1] * f[1] + f[2] * f[2]), w, r, u, a, b, d, k;
        f = [f[0] / l, f[1] / l, f[2] / l];
        w = sqrt(f[0] * f[0] + f[1] * f[1]);
        r = [-f[1] / w, f[0] / w, 0];                                       // to the right, as the picture shows it
        u = [-f[2] * f[0] / w, -f[2] * f[1] / w, w];
        b = (1 - D.my / DEMO_H * 2) * dtan(fov / 2); a = (D.mx / DEMO_W * 2 - 1) * dtan(fov / 2) * DEMO_W / DEMO_H;
        d = [f[0] + r[0] * a + u[0] * b, f[1] + r[1] * a + u[1] * b, f[2] + r[2] * a + u[2] * b];
        k = (y - eye[1]) / (abs(d[1]) < 0.001 ? 0.001 : d[1]);
        return [eye[0] + d[0] * k, eye[2] + d[2] * k];
    };
    static free_all = function(parts, more) {
        var n = is_struct(parts) ? variable_struct_get_names(parts) : [], i, m = array_concat([view, glow[0], glow[1]], more);
        for (i = 0; i < array_length(n); i++) vertex_delete_buffer(parts[$ n[i]]);
        for (i = 0; i < array_length(m); i++) if (surface_exists(m[i])) surface_free(m[i]);
    };
}
