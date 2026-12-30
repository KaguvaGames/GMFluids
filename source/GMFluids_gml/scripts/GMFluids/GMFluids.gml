// GMFluids: smoke, fire and coloured liquids for 2D games. They flow around walls and answer to what moves in them.
// The graphics card does the work, on ordinary surfaces. Places are those of the room; speeds are pixels in a second.

#macro FLUIDS_FAST 400          // the highest speed, in cells a second

/// @func fluids_create(x, y, width, height, [settings])
/// @desc A place full of still air or water. settings is a struct, each entry is optional: cell (the size of a cell in pixels; without it 144 cells are as high as the place),
/// fine (3: how many pixels of colour are along one cell's side), open (["top"]: the sides where things leave it, of "left", "top", "right" and "bottom"; the others are walls),
/// passes (20: how exactly it flows around walls), float (true: finer colours where the graphics card can).
/// @returns {struct} the fluid: give it to the other functions, and set its variables (see the guide) as you like. undefined when the size is no size
function fluids_create(x, y, width, height, settings = {}) {
    x = __fluids_number(x, 0); y = __fluids_number(y, 0);
    width = __fluids_number(width, 0); height = __fluids_number(height, 0);
    if (width < 1 || height < 1) return undefined;
    return new __Fluids(x, y, width, height, is_struct(settings) ? settings : {});
}

/// @func fluids_destroy(fluid)
/// @desc Frees its surfaces. Call it in Clean Up.
function fluids_destroy(fluid) {
    if (!is_instanceof(fluid, __Fluids) || fluid.destroyed) return;
    fluid.destroyed = true;
    fluid.__free();
}

/// @func fluids_preset(fluid, name)
/// @desc How it behaves and looks: "smoke", "fire", "ink" (in water), "fog" or "magic".
/// @returns {bool} false when there is no such preset
function fluids_preset(fluid, name) {
    static list = {
        smoke: { swirl: 9, lift: 160, weight: -26, calm: 0.72, fade_seconds: 5, cool: 0.55, cool_hot: 1.6, rough: 60, smoke: 1.6, solid: 0.8, shade: 0.30 },
        fire: { swirl: 11, lift: 420, weight: -30, calm: 0.62, fade_seconds: 3.2, cool: 0.85, cool_hot: 2.6, rough: 420, smoke: 2.2, solid: 0.8, shade: 0.34 },
        ink: { swirl: 1.5, lift: 60, weight: 9, calm: 0.86, fade_seconds: 40, cool: 1, cool_hot: 1, rough: 0, smoke: 0, solid: 0.35, shade: 0.10 },
        fog: { swirl: 2, lift: 40, weight: 22, calm: 0.80, fade_seconds: 60, cool: 1, cool_hot: 1, rough: 0, smoke: 0, solid: 0.5, shade: 0.12 },
        magic: { swirl: 26, lift: 60, weight: 0, calm: 0.50, fade_seconds: 1.8, cool: 1, cool_hot: 1, rough: 0, smoke: 0, solid: 0, shade: 0 }
    };
    if (!is_instanceof(fluid, __Fluids) || !is_string(name) || !variable_struct_exists(list, name)) return false;
    var p = variable_struct_get(list, name), names = variable_struct_get_names(p), i;
    for (i = 0; i < array_length(names); i++) variable_struct_set(fluid, names[i], variable_struct_get(p, names[i]));
    return true;
}

// ---- What the game puts in ------------------------------------------------------------------------------------------

/// @func fluids_add(fluid, x, y, radius, what)
/// @desc Something that gives smoke, fire or a wind, for as long as you call this every step: call it before fluids_update. what is a struct, each entry is optional: colour, amount
/// (0 to 1: how much of that colour), heat (0 to 1), vx and vy (blow at this speed), push (0 to 1: how much it obeys them; 1 when there are vx or vy).
function fluids_add(fluid, x, y, radius, what) {
    if (is_instanceof(fluid, __Fluids)) fluid.__put(x, y, radius, what, false);
}

/// @func fluids_burst(fluid, x, y, radius, what)
/// @desc The same, but once: a puff, a drop, an explosion. burst (a speed) in what blows away from the middle to all sides.
function fluids_burst(fluid, x, y, radius, what) {
    if (is_instanceof(fluid, __Fluids)) fluid.__put(x, y, radius, what, true);
}

/// @func fluids_push(fluid, x, y, radius, vx, vy)
/// @desc A thing that moves through it, at this speed: a player, a ball, a hand. Call it every step, before fluids_update.
function fluids_push(fluid, x, y, radius, vx, vy) {
    if (is_instanceof(fluid, __Fluids)) fluid.__put(x, y, radius, { vx: vx, vy: vy, push: 0.8 }, false);
}

/// @func fluids_set_walls(fluid, draw)
/// @desc Walls that it flows around: draw is a function that draws them, at their places in the room, in any colour; what is more than half opaque is a wall. It is called now, and again
/// when a surface was lost. Call this again when walls move. undefined: no walls.
function fluids_set_walls(fluid, draw = undefined) {
    if (!is_instanceof(fluid, __Fluids) || fluid.destroyed) return;
    fluid.__walls = __fluids_callable(draw) ? draw : undefined;
    fluid.__cells_ready = false;
}

/// @func fluids_paint(fluid, draw, [fire])
/// @desc Draws anything into it: sprites and texts become smoke or ink, at their places in the room. With fire true, white is hot and black is cold.
function fluids_paint(fluid, draw, fire = false) {
    if (!is_instanceof(fluid, __Fluids) || fluid.destroyed || !__fluids_callable(draw)) return;
    with (fluid) {
        var old = __fluids_begin();
        __ready();
        __into(fire == true ? __fire[__now] : __colour[__now], fine);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
        draw();
        surface_reset_target();
        __fluids_end(old);
    }
}

/// @func fluids_clear(fluid)
/// @desc Everything is still and empty again. Walls stay.
function fluids_clear(fluid) {
    if (is_instanceof(fluid, __Fluids) && !fluid.destroyed) { fluid.__blank = true; fluid.__puts = []; fluid.__sensed = false; }
}

// ---- Asking ----------------------------------------------------------------------------------------------------------

/// @func fluids_sense(fluid)
/// @desc Reads a small copy back from the graphics card, for fluids_get. That takes time (see the README): call it every few steps, and only when you need it.
/// In browsers the answer can be a picture old.
function fluids_sense(fluid) {
    if (!is_instanceof(fluid, __Fluids) || fluid.destroyed) return;
    with (fluid) __sense();
}

/// @func fluids_get(fluid, x, y)
/// @desc What is here, as it was at the last fluids_sense: vx and vy (up to 128 cells a second), heat and amount (0 to 1).
/// @returns {struct}
function fluids_get(fluid, x, y) {
    var r = { vx: 0, vy: 0, heat: 0, amount: 0 };
    if (!is_instanceof(fluid, __Fluids) || fluid.destroyed || !fluid.__sensed) return r;
    x = __fluids_number(x, 0); y = __fluids_number(y, 0);
    with (fluid) {
        var u = ((x - self.x) / cell + 1) / __w * __sw - 0.5, v = ((y - self.y) / cell + 1) / __h * __sh - 0.5, i, j, k, list = [0, 0, 0, 0];
        if (u < -0.5 || v < -0.5 || u > __sw - 0.5 || v > __sh - 0.5) return r;
        u = clamp(u, 0, __sw - 1); v = clamp(v, 0, __sh - 1);
        i = min(floor(u), __sw - 2); j = min(floor(v), __sh - 2);
        u -= i; v -= j;
        for (k = 0; k < 4; k++) {
            var o = (j * __sw + i) * 4 + k;
            list[k] = lerp(lerp(buffer_peek(__buffer, o, buffer_u8), buffer_peek(__buffer, o + 4, buffer_u8), u), lerp(buffer_peek(__buffer, o + __sw * 4, buffer_u8), buffer_peek(__buffer, o + __sw * 4 + 4, buffer_u8), u), v) / 255;
        }
        // 127.5 is the middle of the bytes
        r.vx = abs(list[0] - 0.5) < 0.004 ? 0 : (list[0] - 0.5) * 256 * cell;
        r.vy = abs(list[1] - 0.5) < 0.004 ? 0 : (list[1] - 0.5) * 256 * cell;
        r.heat = list[2];
        r.amount = list[3];
    }
    return r;
}

// ---- Inside ----------------------------------------------------------------------------------------------------------

/// @ignore a number that can be trusted
function __fluids_number(v, other_value, low = undefined, high = undefined) {
    if (!is_numeric(v) || is_nan(v) || is_infinity(v)) return other_value;
    if (!is_undefined(low) && v < low) return low;
    if (!is_undefined(high) && v > high) return high;
    return v;
}

/// @ignore whether this is a function of the game: a small number is only the index of one of GameMaker's own
function __fluids_callable(f) {
    return is_callable(f) && (!is_real(f) || f >= 100000);
}

/// @ignore flat drawing that nothing of the game disturbs
function __fluids_begin() {
    var old = { view: matrix_get(matrix_view), projection: matrix_get(matrix_projection), world: matrix_get(matrix_world), shader: shader_current(), colour: draw_get_colour(), alpha: draw_get_alpha() };
    if (old.shader != -1) shader_reset();
    gpu_push_state();
    gpu_set_ztestenable(false);
    gpu_set_zwriteenable(false);
    gpu_set_cullmode(cull_noculling);
    gpu_set_alphatestenable(false);
    gpu_set_blendenable(false);
    gpu_set_fog(false, c_black, 0, 1);
    gpu_set_colourwriteenable(true, true, true, true);
    gpu_set_tex_filter(false);
    gpu_set_tex_repeat(false);
    draw_set_colour(c_white);
    draw_set_alpha(1);
    matrix_set(matrix_world, matrix_build_identity());
    return old;
}

/// @ignore
function __fluids_end(old) {
    gpu_pop_state();
    draw_set_colour(old.colour);
    draw_set_alpha(old.alpha);
    matrix_set(matrix_view, old.view);
    matrix_set(matrix_projection, old.projection);
    matrix_set(matrix_world, old.world);
    if (old.shader != -1) shader_set(old.shader);
}

/// @ignore the uniforms, looked up once
function __fluids_kit() {
    static kit = undefined;
    if (!is_undefined(kit)) return kit;
    kit = {};
    var list = [
        ["cells", shd_fluids_cells, ["u_size", "u_open", "u_have"], []],
        ["carry", shd_fluids_carry, ["u_size", "u_step"], []],
        ["turn", shd_fluids_turn, ["u_size"], []],
        ["force", shd_fluids_force, ["u_size", "u_force", "u_wind", "u_put", "u_way", "u_puts"], ["u_turn_map", "u_colour_map", "u_fire_map"]],
        ["gap", shd_fluids_gap, ["u_size", "u_keep"], ["u_cells_map", "u_press_map"]],
        ["press", shd_fluids_press, ["u_size"], []],
        ["even", shd_fluids_even, ["u_size"], ["u_press_map"]],
        ["colour", shd_fluids_colour, ["u_size", "u_dye", "u_step", "u_fade", "u_smoke"], ["u_speed_map", "u_cells_map", "u_fire_map"]],
        ["fire", shd_fluids_fire, ["u_size", "u_dye", "u_step", "u_cool"], ["u_speed_map", "u_cells_map"]],
        ["show", shd_fluids_show, ["u_dye", "u_light", "u_light_colour", "u_dark", "u_hot"], ["u_fire_map"]],
        ["sense", shd_fluids_sense, ["u_size"], ["u_colour_map", "u_fire_map"]]
    ], i, j, u;
    for (i = 0; i < array_length(list); i++) {
        u = { shader: list[i][1] };
        for (j = 0; j < array_length(list[i][2]); j++) variable_struct_set(u, list[i][2][j], shader_get_uniform(list[i][1], list[i][2][j]));
        for (j = 0; j < array_length(list[i][3]); j++) variable_struct_set(u, list[i][3][j], shader_get_sampler_index(list[i][1], list[i][3][j]));
        variable_struct_set(kit, list[i][0], u);
    }
    return kit;
}

/// @ignore
function __Fluids(_x, _y, _width, _height, settings) constructor {
    static take = function(s, name, other_value, low = undefined, high = undefined) {
        return variable_struct_exists(s, name) ? __fluids_number(variable_struct_get(s, name), other_value, low, high) : other_value;
    };
    destroyed = false;
    x = _x; y = _y; width = _width; height = _height;
    cell = take(settings, "cell", _height / 144, max(_width, _height) / 1022, max(1, min(_width, _height) / 4));
    fine = round(take(settings, "fine", 3, 1, 8));
    passes = round(take(settings, "passes", 20, 1, 100));
    var i, o = variable_struct_exists(settings, "open") ? settings.open : ["top"], fl = !variable_struct_exists(settings, "float") || settings.float != false;
    open = [0, 0, 0, 0];
    if (is_string(o)) o = [o];
    if (is_array(o)) for (i = 0; i < array_length(o); i++) {
        if (o[i] == "left") open[0] = 1;
        if (o[i] == "top") open[1] = 1;
        if (o[i] == "right") open[2] = 1;
        if (o[i] == "bottom") open[3] = 1;
    }
    // how it behaves: all of these can be changed at any time
    swirl = 9;                          // keeps small whirls alive
    lift = 160;                         // how fast heat rises, in cells for each second and second
    weight = -26;                       // the same for colour: more than 0 sinks
    calm = 0.72;                        // what is left of its speed after a second
    fade_seconds = 5;                   // colour is half gone after this time; 0: never
    cool = 0.55;                        // how fast fire dies
    cool_hot = 1.6;                     // the same for its hottest parts
    rough = 60;                         // how restless fire is
    smoke = 1.6;                        // how much smoke fire gives
    colour_smoke = #3a3634;
    wind_x = 0; wind_y = 0;             // a push for all of it, pixels for each second and second
    sharp = 1;                          // 0 soft, 1 fine threads
    // how it looks
    light_direction = 60;               // where light comes from, in degrees
    light_colour = #fff0d8;
    dark_colour = #585c70;              // where that light doesn't reach
    solid = 0.8;                        // 0 flat colours, 1 looks thick
    shade = 0.30;                       // how dark its own shadows are
    brightness = 1.5;                   // of fire
    fire_colours = [ #30060a, #d83808, #ff9820, #fff0b0 ];
    speed_of_time = 1;
    time = 0;
    // inside
    __w = ceil(_width / cell) + 2; __h = ceil(_height / cell) + 2;
    __sw = min(64, __w); __sh = max(2, min(64, round(__sw * __h / __w)));
    if (__h > __w) { __sh = min(64, __h); __sw = max(2, min(64, round(__sh * __w / __h))); }
    __speed = [-1, -1]; __press = [-1, -1]; __colour = [-1, -1]; __fire = [-1, -1]; __cells = -1; __curl = -1; __small = -1; __drawn = -1;
    __now = 0;                          // which of each pair holds the present
    __at = 0;                           // the same for speed and pressure
    __float = fl && surface_format_is_supported(surface_rgba16float);
    __format = __float ? surface_rgba16float : surface_rgba8unorm;
    __walls = undefined; __cells_ready = false; __blank = true; __wait = 0; __puts = []; __buffer = -1; __sensed = false; __steps = 0;

    static __free = function() {
        var list = array_concat(__speed, __press, __colour, __fire, [__cells, __curl, __small, __drawn]), i;
        for (i = 0; i < array_length(list); i++) if (surface_exists(list[i])) surface_free(list[i]);
        if (__buffer != -1) buffer_delete(__buffer);
        __buffer = -1;
    };

    /// all surfaces are there; those that are new are empty
    static __ready = function() {
        var i, fresh = __blank;
        for (i = 0; i < 2; i++) {
            if (!surface_exists(__speed[i])) { __speed[i] = surface_create(__w, __h); fresh = true; }
            if (!surface_exists(__press[i])) { __press[i] = surface_create(__w, __h); fresh = true; }
            if (!surface_exists(__colour[i])) { __colour[i] = surface_create(__w * fine, __h * fine, __format); fresh = true; }
            if (!surface_exists(__fire[i])) { __fire[i] = surface_create(__w * fine, __h * fine, __format); fresh = true; }
        }
        if (!surface_exists(__curl)) __curl = surface_create(__w, __h);
        if (!surface_exists(__cells)) { __cells = surface_create(__w, __h); __cells_ready = false; }
        if (fresh) {
            __blank = false;
            for (i = 0; i < 2; i++) {
                // two bytes 128, 0 are the number zero
                surface_set_target(__speed[i]); draw_clear_alpha(make_colour_rgb(128, 0, 128), 0); surface_reset_target();
                surface_set_target(__press[i]); draw_clear_alpha(make_colour_rgb(128, 0, 128), 0); surface_reset_target();
                surface_set_target(__colour[i]); draw_clear_alpha(c_black, 0); surface_reset_target();
                surface_set_target(__fire[i]); draw_clear_alpha(c_black, 0); surface_reset_target();
            }
        }
        if (!__cells_ready) {
            __cells_ready = true;
            // the walls in twice the cells' size, so that half a cell counts
            if (!surface_exists(__drawn)) __drawn = surface_create(__w * 2, __h * 2);
            __into(__drawn, 2);
            draw_clear_alpha(c_black, 0);
            gpu_set_blendenable(true);
            gpu_set_blendmode(bm_normal);
            if (!is_undefined(__walls)) __walls();
            surface_reset_target();
            gpu_set_blendenable(false);
            draw_set_colour(c_white);
            draw_set_alpha(1);
            matrix_set(matrix_world, matrix_build_identity());
            var u = __fluids_kit().cells;
            gpu_set_tex_filter(true);
            surface_set_target(__cells);
            shader_set(u.shader);
            shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
            shader_set_uniform_f(u.u_open, open[0], open[1], open[2], open[3]);
            shader_set_uniform_f(u.u_have, is_undefined(__walls) ? 0 : 1);
            draw_surface_stretched(__drawn, 0, 0, __w, __h);
            shader_reset();
            surface_reset_target();
            gpu_set_tex_filter(false);
        }
    };

    /// draws go to a surface with so many pixels for each cell, at the room's places
    static __into = function(s, each) {
        surface_set_target(s);
        var k = each / cell;
        matrix_set(matrix_world, matrix_build(each - self.x * k, each - self.y * k, 0, 0, 0, 0, k, k, 1));
    };

    static __put = function(px, py, r, what, once) {
        if (destroyed || !is_struct(what) || array_length(__puts) >= 512) return;
        r = __fluids_number(r, 0, 0);
        if (r <= 0) return;
        var p = { x: __fluids_number(px, 0), y: __fluids_number(py, 0), r: r, once: once, vx: 0, vy: 0, push: 0, colour: c_white, amount: 0, heat: 0, burst: 0 };
        p.vx = take(what, "vx", 0); p.vy = take(what, "vy", 0);
        p.push = take(what, "push", (variable_struct_exists(what, "vx") || variable_struct_exists(what, "vy")) ? 1 : 0, 0, 1);
        p.amount = take(what, "amount", variable_struct_exists(what, "colour") ? 1 : 0, 0, 1);
        p.colour = take(what, "colour", c_white, 0, 16777215);
        p.heat = take(what, "heat", 0, 0, 1);
        p.burst = take(what, "burst", 0);
        array_push(__puts, p);
    };

    static __run = function(u, target, base) {
        // everything is ready: one picture into the other
        draw_surface_stretched(base, 0, 0, surface_get_width(target), surface_get_height(target));
        shader_reset();
        surface_reset_target();
    };

    /// colour and heat of the game's things, as soft spots
    static __spots = function(target, hot) {
        var i, p, k = fine / cell, n = 0, r, a;

        for (i = 0; i < array_length(__puts); i++) if ((hot ? __puts[i].heat : __puts[i].amount) > 0) n++;
        if (n == 0) return;
        surface_set_target(target);
        gpu_set_blendenable(true);
        gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha);
        shader_set(shd_fluids_spot);
        draw_primitive_begin(pr_trianglelist);
        for (i = 0; i < array_length(__puts); i++) {
            p = __puts[i];
            a = hot ? p.heat : p.amount;
            if (a <= 0) continue;
            // the spot fades to its rim: a bit larger looks as large as asked
            r = max(p.r * 1.25 * k, 1.2);
            var c = hot ? c_white : p.colour, x1 = (p.x - self.x) * k + fine - r, y1 = (p.y - self.y) * k + fine - r, x2 = x1 + r * 2, y2 = y1 + r * 2;
            // each step brings it a part of the way, a burst all of it
            if (!p.once) a = 1 - power(1 - min(a, 0.999), 0.35);
            draw_vertex_texture_colour(x1, y1, 0, 0, c, a); draw_vertex_texture_colour(x2, y1, 1, 0, c, a); draw_vertex_texture_colour(x1, y2, 0, 1, c, a);
            draw_vertex_texture_colour(x1, y2, 0, 1, c, a); draw_vertex_texture_colour(x2, y1, 1, 0, c, a); draw_vertex_texture_colour(x2, y2, 1, 1, c, a);
        }
        draw_primitive_end();
        shader_reset();
        gpu_set_blendenable(false);
        surface_reset_target();
    };

    /// one step of 1/60 second
    static __step = function(dt) {
        var K = __fluids_kit(), u, a = __at, b = 1 - __at, i, n, p, m, puts = [], burst = [];
        __steps++;
        time += dt;
        // the speed carries itself
        u = K.carry;
        surface_set_target(__speed[b]);
        shader_set(u.shader);
        shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
        shader_set_uniform_f(u.u_step, dt, power(clamp(calm, 0, 1), dt));
        __run(u, __speed[b], __speed[a]);
        // whirls
        u = K.turn;
        surface_set_target(__curl);
        shader_set(u.shader);
        shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
        __run(u, __curl, __speed[b]);
        // pushes, at most 16 in one go
        for (i = 0; i < array_length(__puts); i++) {
            p = __puts[i];
            if (p.push > 0) array_push(puts, [(p.x - self.x) / cell + 1, (p.y - self.y) / cell + 1, max(p.r / cell, 0.8), p.push, p.vx / cell, p.vy / cell]);
            if (p.burst != 0) for (m = 0; m < 8; m++) {
                // eight around it
                array_push(puts, [(p.x + dcos(m * 45) * p.r * 0.8 - self.x) / cell + 1, (p.y - dsin(m * 45) * p.r * 0.8 - self.y) / cell + 1, max(p.r / cell * 0.45, 0.8), 0.9, dcos(m * 45) * p.burst / cell, -dsin(m * 45) * p.burst / cell]);
            }
        }
        n = max(1, ceil(array_length(puts) / 16));
        u = K.force;
        // from b to a, and back when there are more
        for (i = 0; i < n; i++) {
            var place = array_create(64, 0), way = array_create(64, 0), have = min(16, array_length(puts) - i * 16), s = 1 / max(0.0001, cell);
            for (m = 0; m < have; m++) {
                p = puts[i * 16 + m];
                place[m * 4] = p[0]; place[m * 4 + 1] = p[1]; place[m * 4 + 2] = p[2]; place[m * 4 + 3] = p[3];
                way[m * 4] = clamp(p[4], -FLUIDS_FAST, FLUIDS_FAST); way[m * 4 + 1] = clamp(p[5], -FLUIDS_FAST, FLUIDS_FAST);
            }
            surface_set_target(__speed[a]);
            shader_set(u.shader);
            shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
            shader_set_uniform_f(u.u_force, i == 0 ? dt : 0, swirl, lift, weight);
            shader_set_uniform_f(u.u_wind, wind_x * s, wind_y * s, rough, time mod 100);
            shader_set_uniform_f_array(u.u_put, place);
            shader_set_uniform_f_array(u.u_way, way);
            shader_set_uniform_f(u.u_puts, max(0, have));
            texture_set_stage(u.u_turn_map, surface_get_texture(__curl));
            texture_set_stage(u.u_colour_map, surface_get_texture(__colour[__now]));
            texture_set_stage(u.u_fire_map, surface_get_texture(__fire[__now]));
            gpu_set_tex_filter_ext(u.u_colour_map, true);
            gpu_set_tex_filter_ext(u.u_fire_map, true);
            __run(u, __speed[a], __speed[b]);
            gpu_set_tex_filter(false);
            a = 1 - a; b = 1 - b;
        }
        // now b holds the speed
        u = K.gap;
        surface_set_target(__press[a]);
        shader_set(u.shader);
        shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
        shader_set_uniform_f(u.u_keep, 0.8);
        texture_set_stage(u.u_cells_map, surface_get_texture(__cells));
        texture_set_stage(u.u_press_map, surface_get_texture(__press[b]));
        __run(u, __press[a], __speed[b]);
        u = K.press;
        m = a;
        repeat (passes) {
            surface_set_target(__press[1 - m]);
            shader_set(u.shader);
            shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
            __run(u, __press[1 - m], __press[m]);
            m = 1 - m;
        }
        u = K.even;
        surface_set_target(__speed[a]);
        shader_set(u.shader);
        shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
        texture_set_stage(u.u_press_map, surface_get_texture(__press[m]));
        __run(u, __speed[a], __speed[b]);
        __at = a;
        // next time the last pressure is read from the other one of the pair
        if (m != a) { i = __press[0]; __press[0] = __press[1]; __press[1] = i; }
        // colour and heat
        __spots(__colour[__now], false);
        __spots(__fire[__now], true);
        a = __now; b = 1 - a;
        for (i = 0; i < 2; i++) {
            u = i == 0 ? K.colour : K.fire;
            surface_set_target(i == 0 ? __colour[b] : __fire[b]);
            gpu_set_tex_filter(true);
            shader_set(u.shader);
            shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
            shader_set_uniform_f(u.u_dye, __w * fine, __h * fine, 1 / (__w * fine), 1 / (__h * fine));
            shader_set_uniform_f(u.u_step, dt, clamp(sharp, 0, 1), __float ? 0 : 1 / 255, (__steps * 13) mod 97);
            if (i == 0) {
                shader_set_uniform_f(u.u_fade, fade_seconds > 0 ? power(0.5, dt / fade_seconds) : 1, max(0, smoke), 0, 0);
                shader_set_uniform_f(u.u_smoke, colour_get_red(colour_smoke) / 255, colour_get_green(colour_smoke) / 255, colour_get_blue(colour_smoke) / 255, 1);
                texture_set_stage(u.u_fire_map, surface_get_texture(__fire[a]));
                gpu_set_tex_filter_ext(u.u_fire_map, true);
            }
            else shader_set_uniform_f(u.u_cool, cool, cool_hot, 0, 0);
            texture_set_stage(u.u_speed_map, surface_get_texture(__speed[__at]));
            gpu_set_tex_filter_ext(u.u_speed_map, false);
            texture_set_stage(u.u_cells_map, surface_get_texture(__cells));
            gpu_set_tex_filter_ext(u.u_cells_map, false);
            __run(u, i == 0 ? __colour[b] : __fire[b], i == 0 ? __colour[a] : __fire[a]);
            gpu_set_tex_filter(false);
        }
        __now = b;
        // a burst is over
        for (i = array_length(__puts) - 1; i >= 0; i--) if (__puts[i].once) array_delete(__puts, i, 1);
    };

    static __sense = function() {
        var old = __fluids_begin(), u = __fluids_kit().sense;
        __ready();
        if (__buffer == -1) __buffer = buffer_create(__sw * __sh * 4, buffer_fixed, 1);
        if (!surface_exists(__small)) __small = surface_create(__sw, __sh);
        surface_set_target(__small);
        shader_set(u.shader);
        shader_set_uniform_f(u.u_size, __w, __h, 1 / __w, 1 / __h);
        texture_set_stage(u.u_colour_map, surface_get_texture(__colour[__now]));
        texture_set_stage(u.u_fire_map, surface_get_texture(__fire[__now]));
        gpu_set_tex_filter_ext(u.u_colour_map, true);
        gpu_set_tex_filter_ext(u.u_fire_map, true);
        __run(u, __small, __speed[__at]);
        gpu_set_tex_filter(false);
        buffer_get_surface(__buffer, __small, 0);
        __sensed = true;
        __fluids_end(old);
    };
}
