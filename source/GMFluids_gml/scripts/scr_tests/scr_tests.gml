// The checks of the self-test. Each is [title, function].

function test_list() {
    return [
        ["wrong input", test_wrong],
        ["the grid", test_grid],
        ["nothing happens by itself", test_still],
        ["pushing", test_push],
        ["nothing gets lost or squeezed", test_even],
        ["walls", test_walls],
        ["things are carried", test_carry],
        ["heat rises, ink sinks", test_lift],
        ["time", test_time],
        ["fading and cooling", test_fade],
        ["bursts", test_burst],
        ["open sides", test_open],
        ["painting", test_paint],
        ["what is drawn", test_drawn],
        ["coarse colours", test_coarse],
        ["surfaces that are lost", test_lost],
        ["drops become liquid", test_liquid],
        ["state", test_state],
        ["speed", test_speed]
    ];
}

/// Runs so many steps of 1/60 second; each step may do something first.
function test_run(f, steps, each = undefined) {
    repeat (steps) { if (!is_undefined(each)) each(f); fluids_update(f, 1 / 60); }
}

/// Sums over the small copy: how much, where its middle is, how hot, the fastest.
function test_total(f) {
    var r = { amount: 0, x: 0, y: 0, heat: 0, hx: 0, hy: 0, fast: 0 }, i, j, v, h, px, py, o;
    fluids_sense(f);
    for (j = 0; j < f.__sh; j++) for (i = 0; i < f.__sw; i++) {
        o = (j * f.__sw + i) * 4;
        px = f.x + ((i + 0.5) / f.__sw * f.__w - 1) * f.cell; py = f.y + ((j + 0.5) / f.__sh * f.__h - 1) * f.cell;
        v = buffer_peek(f.__buffer, o + 3, buffer_u8) / 255; h = buffer_peek(f.__buffer, o + 2, buffer_u8) / 255;
        r.amount += v; r.x += v * px; r.y += v * py;
        r.heat += h; r.hx += h * px; r.hy += h * py;
        r.fast = max(r.fast, abs(buffer_peek(f.__buffer, o, buffer_u8) - 127.5), abs(buffer_peek(f.__buffer, o + 1, buffer_u8) - 127.5));
    }
    if (r.amount > 0) { r.x /= r.amount; r.y /= r.amount; }
    if (r.heat > 0) { r.hx /= r.heat; r.hy /= r.heat; }
    return r;
}

/// The whole speed as numbers: [x of each cell's left side ..., y of each cell's upper side ...], in cells a second
function test_speeds(f) {
    var b = buffer_create(f.__w * f.__h * 4, buffer_fixed, 1), n = f.__w * f.__h, u = array_create(n), v = array_create(n), i;
    buffer_get_surface(b, f.__speed[f.__at], 0);
    for (i = 0; i < n; i++) {
        u[i] = (buffer_peek(b, i * 4, buffer_u8) * 256 + buffer_peek(b, i * 4 + 1, buffer_u8) - 32768) / 32767 * FLUIDS_FAST;
        v[i] = (buffer_peek(b, i * 4 + 2, buffer_u8) * 256 + buffer_peek(b, i * 4 + 3, buffer_u8) - 32768) / 32767 * FLUIDS_FAST;
    }
    buffer_delete(b);
    return { u: u, v: v, w: f.__w, h: f.__h };
}

function test_wrong() {
    var bad = [undefined, "text", NaN, infinity, -5, {}, [], noone], i, f, v, r;
    for (i = 0; i < array_length(bad); i++) {
        v = bad[i];
        test_ok(is_undefined(fluids_create(0, 0, v, 100)) && is_undefined(fluids_create(0, 0, 100, v)), "no size, no fluid " + string(i));
        f = fluids_create(v, v, 200, 100, v);
        test_ok(is_struct(f) && !is_nan(f.x) && !is_nan(f.cell) && f.cell > 0, "wrong settings " + string(i));
        fluids_destroy(f);
        f = fluids_create(0, 0, 200, 100, { cell: v, fine: v, passes: v, open: v, float: v });
        test_ok(is_struct(f) && f.cell > 0 && f.cell <= 25 && f.fine >= 1 && f.passes >= 1, "wrong entries " + string(i));
        test_ok(fluids_preset(f, v) == false, "no such preset " + string(i));
        fluids_add(f, v, v, v, v); fluids_add(f, 50, 50, 20, { colour: v, amount: v, heat: v, vx: v, vy: v, push: v });
        fluids_burst(f, v, v, v, v); fluids_burst(f, 50, 50, 20, { burst: v });
        fluids_push(f, v, v, v, v, v); fluids_push(f, 50, 50, 10, v, v);
        fluids_set_walls(f, v); fluids_paint(f, v);
        fluids_update(f, v); fluids_update(f, 1 / 60);
        test_ok(!is_nan(f.time), "time stays a number " + string(i));
        fluids_sense(f);
        r = fluids_get(f, v, v);
        test_ok(is_struct(r) && !is_nan(r.vx) && !is_nan(r.amount), "a place for wrong input " + string(i));
        fluids_destroy(f);
        // no fluid at all
        fluids_add(v, 0, 0, 1, {}); fluids_burst(v, 0, 0, 1, {}); fluids_push(v, 0, 0, 1, 1, 1); fluids_set_walls(v); fluids_paint(v, undefined); fluids_clear(v); fluids_sense(v); fluids_update(v, 1); fluids_destroy(v);
        test_ok(fluids_draw(v) == false && fluids_get(v, 0, 0).amount == 0 && fluids_preset(v, "ink") == false, "no fluid " + string(i));
        test_ok(is_undefined(fluids_liquid_create(0, 0, v, v)) && fluids_liquid_draw(v, undefined) == false, "no liquid " + string(i));
        fluids_liquid_destroy(v);
    }
    f = fluids_create(0, 0, 100, 100);
    fluids_destroy(f); fluids_destroy(f);
    fluids_update(f, 1); fluids_add(f, 5, 5, 5, { amount: 1 }); fluids_sense(f); fluids_clear(f);
    test_ok(fluids_draw(f) == false, "a destroyed fluid");
}

function test_grid() {
    var f = fluids_create(10, 20, 320, 180, { cell: 5 });
    test_ok(f.__w == 66 && f.__h == 38, "320 x 180 with cells of 5: 64 x 36 and a rim");
    fluids_destroy(f);
    f = fluids_create(0, 0, 1280, 720);
    test_ok(f.__h == 146, "144 cells high when nothing is said");
    fluids_destroy(f);
    f = fluids_create(0, 0, 100000, 1000, { cell: 1 });
    test_ok(f.__w <= 1026, "not more than 1024 cells: " + string(f.__w));
    fluids_destroy(f);
    f = fluids_create(0, 0, 320, 180, { cell: 5, open: ["left", "bottom", "nowhere"] });
    test_ok(f.open[0] == 1 && f.open[1] == 0 && f.open[2] == 0 && f.open[3] == 1, "open sides");
    fluids_destroy(f);
    test_log("finer colours (16-bit float surfaces): " + (surface_format_is_supported(surface_rgba16float) ? "yes" : "no"));
}

function test_still() {
    var f = fluids_create(0, 0, 320, 180, { cell: 5 }), t, s, i, most = 0;
    fluids_preset(f, "smoke");
    test_run(f, 60);
    t = test_total(f);
    test_near(t.amount, 0, 0, "no colour"); test_near(t.heat, 0, 0, "no heat");
    s = test_speeds(f);
    for (i = 0; i < array_length(s.u); i++) most = max(most, abs(s.u[i]), abs(s.v[i]));
    test_near(most, 0, 0, "no speed after a second");
    fluids_destroy(f);
}

function test_push() {
    static ways = [[1, 0], [-1, 0], [0, 1], [0, -1]];
    var i, f, g, w;
    for (i = 0; i < 4; i++) {
        w = ways[i];
        f = fluids_create(100, 50, 320, 180, { cell: 5, open: [] });
        fluids_preset(f, "ink");
        global.test_way = w;
        test_run(f, 20, function(f) { fluids_push(f, 260, 140, 25, global.test_way[0] * 100, global.test_way[1] * 100); });
        fluids_sense(f);
        g = fluids_get(f, 260, 140);
        test_near(g.vx, w[0] * 100, 35, "speed along x, way " + string(i));
        test_near(g.vy, w[1] * 100, 35, "speed along y, way " + string(i));
        // what is pushed away comes back at the sides
        g = fluids_get(f, 260 + w[1] * 62, 140 + w[0] * 62);
        test_ok(g.vx * w[0] + g.vy * w[1] < -1, "it flows back at the side, way " + string(i) + ": " + string(g.vx * w[0] + g.vy * w[1]));
        fluids_destroy(f);
    }
}

function test_even() {
    // what flows into a cell flows out of it
    var f = fluids_create(0, 0, 320, 180, { cell: 5, open: [], passes: 60 }), s, i, j, k, most = 0, sum = 0, fast = 0, n = 0, d;
    fluids_preset(f, "ink");
    test_run(f, 30, function(f) { fluids_push(f, 100, 90, 25, 150, 40); });
    s = test_speeds(f);
    for (j = 1; j < s.h - 1; j++) for (i = 1; i < s.w - 1; i++) {
        k = j * s.w + i;
        d = abs(s.u[k + 1] - s.u[k] + s.v[k + s.w] - s.v[k]);
        most = max(most, d); sum += d; n++;
        fast = max(fast, abs(s.u[k]), abs(s.v[k]));
    }
    test_ok(fast > 10, "it moves: " + string(fast) + " cells a second");
    test_ok(sum / n < fast * 0.01, "on average " + string_format(sum / n, 1, 4) + " of " + string(fast));
    test_ok(most < fast * 0.25, "at most " + string_format(most, 1, 4));
    // nothing goes through the rim
    most = 0;
    for (j = 1; j < s.h - 1; j++) most = max(most, abs(s.u[j * s.w + 1]), abs(s.u[j * s.w + s.w - 1]));
    for (i = 1; i < s.w - 1; i++) most = max(most, abs(s.v[s.w + i]), abs(s.v[(s.h - 1) * s.w + i]));
    test_near(most, 0, 0.02, "nothing goes through the closed sides");
    fluids_destroy(f);
}

function test_walls() {
    var f = fluids_create(0, 0, 320, 180, { cell: 5, open: [] }), g, i, most = 0, t;
    fluids_preset(f, "ink");
    f.weight = 0;
    fluids_set_walls(f, function() { draw_rectangle(150, -10, 169, 200, false); });
    test_run(f, 150, function(f) { fluids_add(f, 80, 90, 20, { colour: c_blue, amount: 1, vx: 200, vy: 0 }); });
    fluids_sense(f);
    test_ok(fluids_get(f, 135, 90).amount > 0.2, "colour comes to the wall: " + string(fluids_get(f, 135, 90).amount));
    for (i = 10; i < 180; i += 10) most = max(most, fluids_get(f, 185, i).amount, fluids_get(f, 250, i).amount);
    test_near(most, 0, 0, "nothing comes through");
    test_near(fluids_get(f, 160, 90).amount, 0, 0.01, "nothing in the wall");
    // a hole in the wall
    fluids_set_walls(f, function() { draw_rectangle(150, -10, 169, 70, false); draw_rectangle(150, 110, 169, 200, false); });
    test_run(f, 150, function(f) { fluids_add(f, 80, 90, 20, { colour: c_blue, amount: 1, vx: 200, vy: 0 }); });
    fluids_sense(f);
    g = fluids_get(f, 200, 90);
    test_ok(g.amount > 0.2 && g.vx > 5, "through a hole it comes: " + string(g));
    // no walls any more
    fluids_set_walls(f);
    fluids_clear(f);
    test_run(f, 60, function(f) { fluids_add(f, 110, 30, 20, { colour: c_blue, amount: 1, vx: 200, vy: 0 }); });
    t = test_total(f);
    test_ok(t.x > 130, "walls taken away: " + string(t.x));
    fluids_destroy(f);
}

function test_carry() {
    // a steady wind along each way carries a spot as far as it should
    static ways = [[1, 0], [-1, 0], [0, 1], [0, -1]];
    var i, f, t, s, w;
    for (i = 0; i < 4; i++) {
        w = ways[i];
        f = fluids_create(-160, -160, 320, 320, { cell: 5, open: ["left", "top", "right", "bottom"] });
        f.weight = 0; f.swirl = 0; f.fade_seconds = 0; f.calm = 1;
        global.test_way = w;
        fluids_burst(f, 0, 0, 25, { colour: c_red, amount: 1 });
        test_run(f, 1, function(f) { fluids_add(f, 0, 0, 5000, { vx: global.test_way[0] * 60, vy: global.test_way[1] * 60 }); });
        s = test_total(f);
        test_run(f, 60, function(f) { fluids_add(f, 0, 0, 5000, { vx: global.test_way[0] * 60, vy: global.test_way[1] * 60 }); });
        t = test_total(f);
        test_near(t.x - s.x, w[0] * 60, 2.5, "a second at 60, x, way " + string(i));
        test_near(t.y - s.y, w[1] * 60, 2.5, "a second at 60, y, way " + string(i));
        test_near(t.amount / s.amount, 1, 0.05, "all of it is still there, way " + string(i));
        fluids_destroy(f);
    }
}

function test_lift() {
    var f = fluids_create(0, 0, 320, 320, { cell: 5, open: [] }), a, b;
    fluids_preset(f, "smoke");
    fluids_burst(f, 160, 240, 30, { heat: 1 });
    a = test_total(f);
    test_run(f, 1); a = test_total(f);
    test_run(f, 40); b = test_total(f);
    test_ok(b.hy < a.hy - 15, "fire rises: " + string(a.hy) + " to " + string(b.hy));
    test_near(b.hx, a.hx, 6, "straight up");
    test_ok(b.amount > 0.5, "and gives smoke: " + string(b.amount));
    fluids_clear(f);
    fluids_preset(f, "ink");
    fluids_burst(f, 160, 80, 30, { colour: c_blue });
    test_run(f, 1); a = test_total(f);
    test_run(f, 120); b = test_total(f);
    test_ok(b.y > a.y + 15, "ink sinks: " + string(a.y) + " to " + string(b.y));
    test_near(b.x, a.x, 6, "straight down");
    // wind blows all of it
    fluids_clear(f);
    f.open = [1, 1, 1, 1]; fluids_set_walls(f);
    f.weight = 0; f.wind_x = 200;
    fluids_burst(f, 100, 160, 30, { colour: c_blue });
    test_run(f, 1); a = test_total(f);
    test_run(f, 50); b = test_total(f);
    test_ok(b.x > a.x + 20, "the wind carries it: " + string(a.x) + " to " + string(b.x));
    fluids_destroy(f);
}

function test_time() {
    // the same second in 30, 60 and 144 pictures
    static rates = [30, 60, 144];
    var i, f, t, first = undefined;
    for (i = 0; i < 3; i++) {
        f = fluids_create(0, 0, 320, 180, { cell: 5 });
        fluids_preset(f, "smoke");
        fluids_burst(f, 160, 150, 25, { heat: 1, colour: c_white, amount: 0.5, vx: 100, vy: 0 });
        repeat (rates[i]) fluids_update(f, 1 / rates[i]);
        t = test_total(f);
        test_ok(abs(f.__steps - 60) <= 1, "60 steps at " + string(rates[i]) + ": " + string(f.__steps));
        if (is_undefined(first)) first = t;
        test_near(t.y, first.y, 1.5, "the same height at " + string(rates[i]));
        test_near(t.amount / first.amount, 1, 0.05, "as much smoke at " + string(rates[i]));
        fluids_destroy(f);
    }
    f = fluids_create(0, 0, 320, 180, { cell: 5 });
    fluids_update(f, 1);
    test_ok(f.__steps == 3, "a long picture gives three steps, not sixty");
    f.speed_of_time = 0;
    fluids_update(f, 1);
    test_ok(f.__steps <= 4, "time can stand still");
    fluids_destroy(f);
}

function test_fade() {
    var f = fluids_create(0, 0, 320, 320, { cell: 5, open: [] }), a, b;
    f.weight = 0; f.swirl = 0; f.lift = 0; f.rough = 0; f.fade_seconds = 1; f.smoke = 0;
    fluids_burst(f, 160, 160, 60, { colour: c_white });
    test_run(f, 1); a = test_total(f);
    test_run(f, 60); b = test_total(f);
    test_near(b.amount / a.amount, 0.5, 0.03, "half is gone after fade_seconds");
    fluids_clear(f);
    f.fade_seconds = 0;
    fluids_burst(f, 160, 160, 60, { colour: c_white });
    test_run(f, 1); a = test_total(f);
    test_run(f, 120); b = test_total(f);
    test_near(b.amount / a.amount, 1, 0.02, "0: it stays");
    fluids_clear(f);
    f.cool = 1; f.cool_hot = 0;
    fluids_burst(f, 160, 160, 60, { heat: 1 });
    test_run(f, 1); a = test_total(f);
    test_run(f, 30); b = test_total(f);
    test_ok(b.heat < a.heat * 0.6 && b.heat > a.heat * 0.2, "fire cools: " + string(b.heat / a.heat));
    test_run(f, 240); b = test_total(f);
    test_near(b.heat, 0, 0, "and goes out");
    fluids_destroy(f);
}

function test_burst() {
    var f = fluids_create(0, 0, 320, 320, { cell: 5, open: ["left", "top", "right", "bottom"] }), i, g, x1, y1;
    f.weight = 0; f.swirl = 0;
    fluids_burst(f, 160, 160, 40, { burst: 600 });
    test_run(f, 1);
    fluids_sense(f);
    for (i = 0; i < 8; i++) {
        x1 = dcos(i * 45); y1 = -dsin(i * 45);
        g = fluids_get(f, 160 + x1 * 55, 160 + y1 * 55);
        test_ok(g.vx * x1 + g.vy * y1 > 5 || abs(g.vx * y1 - g.vy * x1) > 0, "something flies to side " + string(i) + ": " + string(g.vx * x1 + g.vy * y1));
    }
    // it counts once
    test_ok(array_length(f.__puts) == 0, "a burst is over after its step");
    fluids_add(f, 1, 1, 5, { amount: 1 });
    test_run(f, 1);
    test_ok(array_length(f.__puts) == 0, "and what is added too");
    repeat (700) fluids_add(f, 1, 1, 5, { vx: 1 });
    test_ok(array_length(f.__puts) == 512, "not more than 512 in one step");
    fluids_update(f, 1 / 60);
    fluids_destroy(f);
}

function test_open() {
    var f, i, t = [];
    for (i = 0; i < 2; i++) {
        f = fluids_create(0, 0, 200, 200, { cell: 5, open: i == 0 ? ["top"] : [] });
        fluids_preset(f, "smoke");
        f.fade_seconds = 0; f.weight = -200;
        fluids_burst(f, 100, 60, 30, { colour: c_white, vx: 0, vy: -200 });
        test_run(f, 120);
        t[i] = test_total(f).amount;
        fluids_destroy(f);
    }
    test_ok(t[0] < t[1] * 0.5, "smoke leaves at an open side: " + string(t[0]) + ", closed " + string(t[1]));
}

function test_paint() {
    var f = fluids_create(1000, 500, 320, 160, { cell: 5, open: [] });
    f.weight = 0; f.lift = 0;
    fluids_paint(f, function() { draw_rectangle_colour(1040, 540, 1120, 620, c_red, c_red, c_red, c_red, false); });
    fluids_paint(f, function() { draw_rectangle_colour(1200, 540, 1280, 620, c_white, c_white, c_white, c_white, false); }, true);
    fluids_sense(f);
    test_near(fluids_get(f, 1080, 580).amount, 1, 0.02, "a red square is there");
    test_near(fluids_get(f, 1240, 580).amount, 0, 0.02, "the fire isn't colour");
    test_near(fluids_get(f, 1240, 580).heat, 1, 0.02, "it is hot");
    test_near(fluids_get(f, 1160, 580).amount, 0, 0.02, "nothing between them");
    test_near(fluids_get(f, 1080, 515).amount, 0, 0.02, "nor above");
    fluids_clear(f);
    test_near(test_total(f).amount, 0, 0, "cleared");
    fluids_destroy(f);
}

/// A picture of 320 x 180: the fluid over a green ground.
function test_shot(f) {
    var s = surface_create(320, 180), b = buffer_create(320 * 180 * 4, buffer_fixed, 1);
    surface_set_target(s);
    draw_clear(#00ff00);
    test_ok(fluids_draw(f), "it is drawn");
    surface_reset_target();
    buffer_get_surface(b, s, 0);
    surface_free(s);
    return b;
}
function test_pixel(b, px, py) { var o = (py * 320 + px) * 4; return [buffer_peek(b, o, buffer_u8), buffer_peek(b, o + 1, buffer_u8), buffer_peek(b, o + 2, buffer_u8)]; }

function test_drawn() {
    var f = fluids_create(0, 0, 320, 180, { cell: 5, open: [] }), b, p;
    f.solid = 0; f.weight = 0;
    b = test_shot(f);
    p = test_pixel(b, 160, 90);
    test_ok(p[0] == 0 && p[1] == 255 && p[2] == 0, "empty is not seen " + string(p));
    buffer_delete(b);
    fluids_paint(f, function() { draw_rectangle_colour(40, 40, 99, 99, c_red, c_red, c_red, c_red, false); });
    fluids_paint(f, function() { draw_rectangle_colour(200, 100, 259, 159, c_white, c_white, c_white, c_white, false); }, true);
    b = test_shot(f);
    p = test_pixel(b, 70, 70);
    test_ok(p[0] > 240 && p[1] < 12 && p[2] < 12, "red at its place " + string(p));
    p = test_pixel(b, 30, 70); test_ok(p[1] > 240 && p[0] < 12, "not left of it " + string(p));
    p = test_pixel(b, 70, 112); test_ok(p[1] > 240 && p[0] < 12, "not below it " + string(p));
    p = test_pixel(b, 230, 130); test_ok(p[0] > 240 && p[1] > 200, "fire is bright " + string(p));
    p = test_pixel(b, 230, 80); test_ok(p[1] > 240 && p[0] < 12, "not above it " + string(p));
    buffer_delete(b);
    fluids_destroy(f);
}

function test_coarse() {
    // without float surfaces it does the same, within what 8 bits can hold
    var i, f, t = [];
    for (i = 0; i < 2; i++) {
        f = fluids_create(0, 0, 320, 180, { cell: 5, float: i == 0 });
        fluids_preset(f, "smoke");
        f.rough = 0;
        test_run(f, 90, function(f) { fluids_add(f, 160, 150, 16, { colour: c_white, amount: 0.6, heat: 0.7 }); });
        t[i] = test_total(f);
        fluids_destroy(f);
    }
    test_near(t[1].amount / t[0].amount, 1, 0.08, "as much smoke");
    test_near(t[1].heat / t[0].heat, 1, 0.10, "as much fire");
    test_near(t[1].y, t[0].y, 5, "as high");
    // 8 bits must not keep a haze for ever
    f = fluids_create(0, 0, 320, 180, { cell: 5, float: false, open: [] });
    f.fade_seconds = 0.4; f.weight = 0;
    fluids_burst(f, 160, 90, 40, { colour: c_white });
    test_run(f, 400);
    test_near(test_total(f).amount, 0, 1.5, "the last haze goes");
    fluids_destroy(f);
}

function test_lost() {
    var f = fluids_create(0, 0, 320, 180, { cell: 5, open: [] }), list, i, g;
    f.weight = 0;
    fluids_set_walls(f, function() { draw_rectangle(150, -10, 169, 200, false); });
    test_run(f, 5, function(f) { fluids_add(f, 80, 90, 20, { colour: c_blue }); });
    list = array_concat(f.__speed, f.__press, f.__colour, f.__fire, [f.__cells, f.__curl, f.__drawn]);
    for (i = 0; i < array_length(list); i++) if (surface_exists(list[i])) surface_free(list[i]);
    test_ok(fluids_draw(f), "drawing goes on without its surfaces");
    test_near(test_total(f).amount, 0, 0, "it is empty then");
    test_run(f, 90, function(f) { fluids_add(f, 80, 90, 20, { colour: c_blue, vx: 200, vy: 0 }); });
    fluids_sense(f);
    test_ok(fluids_get(f, 100, 90).amount > 0.3, "and works again");
    test_near(fluids_get(f, 200, 90).amount, 0, 0, "the walls are back");
    fluids_destroy(f);
}

function test_liquid() {
    var q = fluids_liquid_create(0, 0, 320, 180, 1), s = surface_create(320, 180), b = buffer_create(320 * 180 * 4, buffer_fixed, 1), p, one, two;
    surface_set_target(s);
    draw_clear(#00ff00);
    test_ok(fluids_liquid_draw(q, function() {
        var d = fluids_liquid_drop();
        draw_sprite_ext(d, 0, 60, 90, 1, 1, 0, c_red, 1);
        draw_sprite_ext(d, 0, 200, 90, 1, 1, 0, c_red, 1); draw_sprite_ext(d, 0, 230, 90, 1, 1, 0, c_red, 1);
    }), "drawn");
    surface_reset_target();
    buffer_get_surface(b, s, 0);
    p = test_pixel(b, 60, 90); test_ok(p[0] > p[1], "a drop " + string(p));
    one = test_pixel(b, 60 + 22, 90); two = test_pixel(b, 215, 90);
    test_ok(one[1] > 200 && one[0] < 60, "it ends where it is thin " + string(one));
    test_ok(two[0] > two[1], "two drops melt together " + string(two));
    p = test_pixel(b, 130, 90); test_ok(p[1] > 250 && p[0] < 5, "nothing elsewhere " + string(p));
    buffer_delete(b); surface_free(s);
    fluids_liquid_destroy(q); fluids_liquid_destroy(q);
    test_ok(fluids_liquid_draw(q, function() { }) == false, "destroyed");
}

function test_state() {
    // the game's own settings are as before
    var f = fluids_create(0, 0, 320, 180, { cell: 5 }), s = surface_create(64, 64), w = matrix_build(3, 4, 5, 10, 20, 30, 1, 2, 3), m, v, p, i, same = true;
    fluids_set_walls(f, function() { draw_set_colour(c_red); draw_rectangle(0, 0, 9, 9, false); });
    surface_set_target(s);
    matrix_set(matrix_world, w);
    v = matrix_get(matrix_view); p = matrix_get(matrix_projection);
    draw_set_colour(c_yellow); draw_set_alpha(0.5);
    gpu_set_ztestenable(true); gpu_set_blendenable(false); gpu_set_tex_filter(true); gpu_set_cullmode(cull_clockwise);
    shader_set(shd_test_plain);
    fluids_add(f, 50, 50, 20, { colour: c_white, heat: 1, vx: 5, vy: 5 });
    fluids_update(f, 1 / 60); fluids_draw(f); fluids_sense(f); fluids_paint(f, function() { draw_circle(50, 50, 9, false); }); fluids_liquid_drop();
    test_ok(shader_current() == shd_test_plain, "the shader");
    shader_reset();
    test_ok(draw_get_colour() == c_yellow && abs(draw_get_alpha() - 0.5) < 0.01, "colour and alpha");
    test_ok(gpu_get_ztestenable() == true && gpu_get_blendenable() == false && gpu_get_tex_filter() == true && gpu_get_cullmode() == cull_clockwise, "drawing settings");
    m = matrix_get(matrix_world); for (i = 0; i < 16; i++) if (abs(m[i] - w[i]) > 0.0001) same = false;
    m = matrix_get(matrix_view); for (i = 0; i < 16; i++) if (abs(m[i] - v[i]) > 0.0001) same = false;
    m = matrix_get(matrix_projection); for (i = 0; i < 16; i++) if (abs(m[i] - p[i]) > 0.0001) same = false;
    test_ok(same, "matrices");
    test_ok(surface_get_target() == s, "the target");
    gpu_set_ztestenable(false); gpu_set_blendenable(true); gpu_set_tex_filter(false); gpu_set_cullmode(cull_noculling);
    draw_set_colour(c_white); draw_set_alpha(1);
    matrix_set(matrix_world, matrix_build_identity());
    surface_reset_target();
    surface_free(s);
    fluids_destroy(f);
}

function test_speed() {
    static sizes = [[9, 3], [5, 3], [3.5, 3], [5, 2]];
    var i, f, t, n = 40, b = buffer_create(4 * 4 * 4, buffer_fixed, 1), s = surface_create(4, 4), up, dr;
    for (i = 0; i < 4; i++) {
        f = fluids_create(0, 0, 1280, 720, { cell: sizes[i][0], fine: sizes[i][1] });
        fluids_preset(f, "fire");
        test_run(f, 5, function(f) { fluids_add(f, 640, 600, 60, { heat: 1 }); });
        t = get_timer();
        test_run(f, 1);
        surface_set_target(s); draw_surface_stretched(f.__colour[f.__now], 0, 0, 4, 4); surface_reset_target();
        buffer_get_surface(b, s, 0);
        n = get_timer() - t > 200000 ? 3 : 40;
        t = get_timer();
        test_run(f, n, function(f) { fluids_add(f, 640, 600, 60, { heat: 1 }); });
        up = (get_timer() - t) / n / 1000;
        surface_set_target(s); draw_surface_stretched(f.__colour[f.__now], 0, 0, 4, 4); surface_reset_target();
        buffer_get_surface(b, s, 0);
        t = (get_timer() - t) / n / 1000;
        test_log("speed: " + string(f.__w - 2) + " x " + string(f.__h - 2) + " cells, colours " + string(f.__w * f.fine) + " x " + string(f.__h * f.fine) + ": " + string_format(t, 1, 2) + " ms each step, of which GML " + string_format(up, 1, 2) + " ms");
        fluids_destroy(f);
    }
    f = fluids_create(0, 0, 1280, 720, { cell: 5 });
    fluids_update(f, 1 / 60);
    t = get_timer();
    repeat (20) fluids_sense(f);
    test_log("speed: fluids_sense " + string_format((get_timer() - t) / 20000, 1, 2) + " ms each");
    fluids_destroy(f);
    buffer_delete(b); surface_free(s);
    // the same in plain GML: one of the 20 passes for the pressure, in a small grid
    var w = 64, h = 36, p = array_create(w * h, 1), q = array_create(w * h, 0), j, k;
    t = get_timer();
    for (j = 1; j < h - 1; j++) for (i = 1; i < w - 1; i++) { k = j * w + i; q[k] = (p[k - 1] + p[k + 1] + p[k - w] + p[k + w]) * 0.25; }
    test_log("speed: plain GML, one pass over 64 x 36 cells: " + string_format((get_timer() - t) / 1000, 1, 2) + " ms");
    test_ok(true, "measured");
}
