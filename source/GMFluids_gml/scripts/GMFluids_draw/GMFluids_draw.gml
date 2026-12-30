// GMFluids: moving it on, and drawing it.

/// @func fluids_update(fluid, seconds)
/// @desc Moves everything on, in steps of 1/60 second: the same at 30 and at 144 pictures a second. Call it once each step, after fluids_add and fluids_push.
function fluids_update(fluid, seconds) {
    if (!is_instanceof(fluid, __Fluids) || fluid.destroyed) return;
    seconds = __fluids_number(seconds, 0, 0, 1) * clamp(fluid.speed_of_time, 0, 2);
    with (fluid) {
        var n = 0, old;
        __wait += seconds * 60;
        // a game that is slow already gets no more than three steps at once
        n = min(3, floor(__wait + 0.001));
        __wait = max(0, min(1, __wait - n));
        if (n > 0) {
            old = __fluids_begin();
            __ready();
            repeat (n) __step(1 / 60);
            __fluids_end(old);
        }
        // what is added each step counts for this one only
        for (var i = array_length(__puts) - 1; i >= 0; i--) if (!__puts[i].once) array_delete(__puts, i, 1);
    }
}

/// @func fluids_draw(fluid, [x], [y], [xscale], [yscale], [colour], [alpha])
/// @desc Draws it at its place in the room, or elsewhere. Call it in a Draw event, between what is behind it and what is in front of it.
/// @returns {bool} false when it couldn't
function fluids_draw(fluid, x = undefined, y = undefined, xscale = 1, yscale = 1, colour = c_white, alpha = 1) {
    if (!is_instanceof(fluid, __Fluids) || fluid.destroyed) return false;
    with (fluid) {
        var u = __fluids_kit().show, shader = shader_current(), hot = [], i, c, d = light_direction, list = fire_colours, k = cell / fine, old;
        x = __fluids_number(x, self.x); y = __fluids_number(y, self.y); xscale = __fluids_number(xscale, 1); yscale = __fluids_number(yscale, 1);
        if (__blank || !surface_exists(__colour[__now]) || !surface_exists(__fire[__now])) { old = __fluids_begin(); __ready(); __fluids_end(old); shader = shader_current(); }
        for (i = 0; i < 4; i++) {
            c = is_array(list) && array_length(list) > 0 ? list[min(i, array_length(list) - 1)] : c_white;
            array_push(hot, colour_get_red(c) / 255, colour_get_green(c) / 255, colour_get_blue(c) / 255);
        }
        gpu_push_state();
        gpu_set_tex_filter(true);
        gpu_set_tex_repeat(false);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_one, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
        shader_set(u.shader);
        shader_set_uniform_f(u.u_dye, 1 / (__w * fine), 1 / (__h * fine), fine * 1.6, shade);
        shader_set_uniform_f(u.u_light, dcos(d), -dsin(d), clamp(solid, 0, 1), brightness);
        shader_set_uniform_f(u.u_light_colour, colour_get_red(light_colour) / 255, colour_get_green(light_colour) / 255, colour_get_blue(light_colour) / 255);
        shader_set_uniform_f(u.u_dark, colour_get_red(dark_colour) / 255, colour_get_green(dark_colour) / 255, colour_get_blue(dark_colour) / 255);
        shader_set_uniform_f_array(u.u_hot, hot);
        texture_set_stage(u.u_fire_map, surface_get_texture(__fire[__now]));
        // without the rim of one cell
        draw_surface_part_ext(__colour[__now], fine, fine, width / k, height / k, x, y, k * xscale, k * yscale, colour, alpha);
        shader_reset();
        gpu_pop_state();
        if (shader != -1) shader_set(shader);
    }
    return true;
}
