// GMFluids: liquid that fills and pours. GameMaker's own physics particles move it; here they get one smooth surface.

/// @func fluids_liquid_create(x, y, width, height, [resolution])
/// @desc A window onto the room in which drops melt together. resolution: 1 is as fine as the room's pixels, 0.5 half of it and faster.
/// @returns {struct} the liquid: set its variables (see the guide) as you like. undefined when the size is no size
function fluids_liquid_create(x, y, width, height, resolution = 0.75) {
    width = __fluids_number(width, 0); height = __fluids_number(height, 0);
    if (width < 1 || height < 1) return undefined;
    return new __FluidsLiquid(__fluids_number(x, 0), __fluids_number(y, 0), width, height, __fluids_number(resolution, 0.75, 0.05, 2));
}

/// @func fluids_liquid_destroy(liquid)
/// @desc Frees its surface. Call it in Clean Up.
function fluids_liquid_destroy(liquid) {
    if (!is_instanceof(liquid, __FluidsLiquid)) return;
    if (surface_exists(liquid.__surface)) surface_free(liquid.__surface);
    liquid.destroyed = true;
}

/// @func fluids_liquid_draw(liquid, draw_drops)
/// @desc Draws drops as one liquid. draw_drops is a function that draws the sprite fluids_liquid_drop() at each drop's place in the room, in its colour: with physics_particle_draw_ext
/// for all particles of a kind, or draw_sprite_ext for your own. The sprite is 64 wide: a scale of radius / 12 suits particles of that radius.
/// @returns {bool} false when it couldn't
function fluids_liquid_draw(liquid, draw_drops) {
    if (!is_instanceof(liquid, __FluidsLiquid) || liquid.destroyed || !__fluids_callable(draw_drops)) return false;
    with (liquid) {
        var w = max(1, ceil(width * resolution)), h = max(1, ceil(height * resolution)), old = __fluids_begin(), S = shd_fluids_liquid, shader = old.shader, d = light_direction;
        if (surface_exists(__surface) && (surface_get_width(__surface) != w || surface_get_height(__surface) != h)) surface_free(__surface);
        if (!surface_exists(__surface)) __surface = surface_create(w, h);
        surface_set_target(__surface);
        draw_clear_alpha(c_black, 0);
        matrix_set(matrix_world, matrix_build(-self.x * resolution, -self.y * resolution, 0, 0, 0, 0, resolution, resolution, 1));
        gpu_set_tex_filter(true);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
        draw_drops();
        surface_reset_target();
        __fluids_end(old);
        gpu_push_state();
        gpu_set_tex_filter(true);
        gpu_set_tex_repeat(false);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_one, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_texel"), 1 / w, 1 / h, resolution, clamp(edge, 0.05, 0.95));
        shader_set_uniform_f(shader_get_uniform(S, "u_light"), dcos(d), -dsin(d), shine, clear);
        shader_set_uniform_f(shader_get_uniform(S, "u_deep"), depth, rim, 0, 0);
        draw_surface_ext(__surface, self.x, self.y, 1 / resolution, 1 / resolution, 0, c_white, 1);
        shader_reset();
        gpu_pop_state();
        if (shader != -1) shader_set(shader);
    }
    return true;
}

/// @func fluids_liquid_drop()
/// @desc The soft round sprite for draw_drops, 64 x 64, its origin in the middle.
/// @returns {asset}
function fluids_liquid_drop() {
    static spr = -1;
    if (spr != -1 && sprite_exists(spr)) return spr;
    var old = __fluids_begin(), s = surface_create(64, 64);
    surface_set_target(s);
    draw_clear_alpha(c_black, 0);
    gpu_set_blendenable(false);
    shader_set(shd_fluids_spot);
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_texture_colour(0, 0, 0, 0, c_white, 1); draw_vertex_texture_colour(64, 0, 1, 0, c_white, 1);
    draw_vertex_texture_colour(0, 64, 0, 1, c_white, 1); draw_vertex_texture_colour(64, 64, 1, 1, c_white, 1);
    draw_primitive_end();
    shader_reset();
    surface_reset_target();
    // white, only its alpha is round
    surface_set_target(s);
    gpu_set_colourwriteenable(true, true, true, false);
    gpu_set_blendenable(false);
    draw_set_colour(c_white);
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex(0, 0); draw_vertex(64, 0); draw_vertex(0, 64); draw_vertex(64, 64);
    draw_primitive_end();
    gpu_set_colourwriteenable(true, true, true, true);
    surface_reset_target();
    spr = sprite_create_from_surface(s, 0, 0, 64, 64, false, false, 32, 32);
    surface_free(s);
    __fluids_end(old);
    return spr;
}

/// @ignore
function __FluidsLiquid(_x, _y, _width, _height, _resolution) constructor {
    destroyed = false;
    x = _x; y = _y; width = _width; height = _height; resolution = _resolution;
    edge = 0.42;                // how much must come together to be liquid: small melts more
    light_direction = 60;
    shine = 1;                  // white lights on it
    clear = 0.25;               // how much one sees through it
    depth = 0.45;               // darker inside
    rim = 0.5;                  // the bright line along its surface
    __surface = -1;
}
