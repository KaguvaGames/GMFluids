// Koi made of ink. Each fish swims through the fluid, pushes it, and leaves its colour behind; petals drift where the water goes.

function PageKoi() : DemoScene() constructor {
    film_seconds = 13; shot_frames = 420;
    fluid = fluids_create(0, 0, DEMO_W, DEMO_H, { cell: 4, fine: 4, open: [] });
    fluids_preset(fluid, "ink");
    with (fluid) { weight = 0; lift = 0; swirl = 3; calm = 0.80; fade_seconds = 5; solid = 0.35; shade = 0.06; }
    fish = [
        { base: #fff4e8, spot: #f03818, ink: #f02c14, ink2: #ff8a20, seed: 1, much: 0.50, size: 1.45, phase: 0, x: 200, y: 360, way: 30, speed: 190, trail: [], beat: 0 },
        { base: #2c3a78, spot: #10142c, ink: #1c2c90, ink2: #0c9aa8, seed: 4, much: 0.52, size: 1.45, phase: 90, x: 1000, y: 250, way: 200, speed: 190, trail: [], beat: 2 },
        { base: #ffc838, spot: #ff8c10, ink: #ffb010, ink2: #f05090, seed: 6, much: 0.42, size: 1.0, phase: 215, x: 640, y: 600, way: 300, speed: 185, trail: [], beat: 4 }
    ];
    petals = [];
    var dice = new DemoDice(5), i;
    for (i = 0; i < 22; i++) array_push(petals, { x: dice.roll(40, 1240), y: dice.roll(40, 680), turn: dice.roll(0, 360), spin: 0, size: dice.roll(0.7, 1.2), vx: 0, vy: 0 });
    tick = 0;
    if (film) repeat (200) step_all(1 / 60);

    static step_all = function(dt) {
        var D = global.demo, i, k, f, a, tx, ty, d, p, w;
        t += dt; tick++;
        for (i = 0; i < 3; i++) {
            f = fish[i];
            a = t * 50 + f.phase;
            tx = 640 + 470 * dsin(a); ty = 360 + 235 * dsin(a * 2);
            if (i == 2) { tx = 640 + 360 * dsin(-a * 1.1); ty = 360 + 250 * dcos(a * 1.1); }
            if (i == 0 && D.held && !D.over_ui) { tx = D.mx; ty = D.my; }
            d = point_distance(f.x, f.y, tx, ty);
            f.speed = lerp(f.speed, clamp(d * 2.0, 90, 460), 1 - exp(-dt * 3));
            a = angle_difference(point_direction(f.x, f.y, tx, ty), f.way);
            f.way += clamp(a * 3.2, -170, 170) * dt;
            f.x += lengthdir_x(f.speed, f.way) * dt; f.y += lengthdir_y(f.speed, f.way) * dt;
            f.beat += dt * (2.2 + f.speed * 0.022);
            array_insert(f.trail, 0, [f.x, f.y]);
            if (array_length(f.trail) > 160) array_pop(f.trail);
            p = spine(f);
            // its body pushes the water aside, its tail gives the ink
            for (k = 2; k < 20; k += 4) { w = p[k]; fluids_push(fluid, w.x, w.y, 24 * f.size, lengthdir_x(f.speed, w.way), lengthdir_y(f.speed, w.way)); }
            w = p[23];
            var beat = dcos(f.beat * 180 / pi), sx = lengthdir_x(1, w.way + 90), sy = lengthdir_y(1, w.way + 90);
            fluids_add(fluid, w.x - lengthdir_x(40 * f.size, w.way), w.y - lengthdir_y(40 * f.size, w.way), 15 * f.size, { colour: f.ink, amount: 0.75, vx: sx * beat * 260 - lengthdir_x(90, w.way), vy: sy * beat * 260 - lengthdir_y(90, w.way), push: 0.45 });
            w = p[8];
            for (k = -1; k <= 1; k += 2) fluids_add(fluid, w.x + lengthdir_x(44 * f.size, w.way + k * 118), w.y + lengthdir_y(44 * f.size, w.way + k * 118), 6.5 * f.size, { colour: f.ink2, amount: 0.6 });
        }
        if (tick mod 3 == 0) fluids_sense(fluid);
        for (i = 0; i < array_length(petals); i++) {
            p = petals[i];
            w = fluids_get(fluid, p.x, p.y);
            k = 1 - exp(-dt * 5);
            p.vx = lerp(p.vx, w.vx * 0.9, k); p.vy = lerp(p.vy, w.vy * 0.9, k);
            p.x = clamp(p.x + p.vx * dt, 20, DEMO_W - 20); p.y = clamp(p.y + p.vy * dt, 20, DEMO_H - 20);
            p.spin = lerp(p.spin, (p.vx - p.vy) * 0.8, k * 0.5);
            p.turn += p.spin * dt;
        }
        fluids_update(fluid, dt);
    };
    static step = function(dt) { step_all(dt); };
    /// 25 places from its nose to the root of its tail, each with its heading
    static spine = function(f) {
        var r = [], i, n = array_length(f.trail), reach = 0, k = 0, gap = 9.4 * f.size, q, a, side, px, py;
        for (i = 0; i < 25; i++) {
            // go back along its way
            px = f.x - lengthdir_x(i * gap, f.way); py = f.y - lengthdir_y(i * gap, f.way);
            while (k < n - 1) {
                q = point_distance(f.trail[k][0], f.trail[k][1], f.trail[k + 1][0], f.trail[k + 1][1]);
                if (reach + q >= i * gap) { a = q > 0 ? (i * gap - reach) / q : 0; px = lerp(f.trail[k][0], f.trail[k + 1][0], a); py = lerp(f.trail[k][1], f.trail[k + 1][1], a); break; }
                reach += q; k++;
            }
            array_push(r, { x: px, y: py, way: f.way });
        }
        for (i = 0; i < 25; i++) r[i].way = i < 24 ? point_direction(r[i + 1].x, r[i + 1].y, r[i].x, r[i].y) : r[23].way;
        // the wave runs to the tail and grows
        for (i = 0; i < 25; i++) {
            side = dsin((f.beat - i * 0.17) * 180 / pi) * (1.5 + 15 * power(i / 24, 2)) * f.size;
            r[i].x += lengthdir_x(side, r[i].way + 90); r[i].y += lengthdir_y(side, r[i].way + 90);
        }
        for (i = 0; i < 24; i++) r[i].way = point_direction(r[i + 1].x, r[i + 1].y, r[i].x, r[i].y);
        r[24].way = r[23].way;
        return r;
    };
    static width = function(v) {
        static rows = [[7], [12.5], [16], [18.5], [20], [20.5], [19.6], [17.4], [14.4], [11.2], [8], [5.8], [4.8]];
        // a round nose
        return demo_curve(rows, v, 0) * (v < 0.055 ? sqrt(1 - sqr(1 - v / 0.055)) : 1);
    };
    static heading = function(way) { return make_colour_rgb(127.5 + 127.5 * dcos(way), 127.5 - 127.5 * dsin(way), 0); };
    /// a fan that starts at one place and opens backwards: u along it, v across from -1 to 1
    static fan = function(x, y, way, long, open, curve, alpha) {
        var i, j, a, c = heading(way), r0, r1;
        for (j = 0; j < 5; j++) {
            draw_primitive_begin(pr_trianglestrip);
            for (i = -8; i <= 8; i++) {
                r0 = j / 5; r1 = (j + 1) / 5;
                a = long * (1 - curve * (1 - abs(i) / 8) * 0.55);
                draw_vertex_texture_colour(x + lengthdir_x(a * r0, way + i / 8 * open * (0.7 + 0.3 * r0)), y + lengthdir_y(a * r0, way + i / 8 * open * (0.7 + 0.3 * r0)), r0, i / 8, c, alpha);
                draw_vertex_texture_colour(x + lengthdir_x(a * r1, way + i / 8 * open * (0.7 + 0.3 * r1)), y + lengthdir_y(a * r1, way + i / 8 * open * (0.7 + 0.3 * r1)), r1, i / 8, c, alpha);
            }
            draw_primitive_end();
        }
    };
    static draw_fish = function(f, shadow) {
        var S = shd_demo_koi, p = spine(f), i, k, w, c, sx, sy, a, b, flap = dsin(f.beat * 90 / pi) * 9, out_ = shadow ? 1.12 : 1, dx = shadow ? 16 : 0, dy = shadow ? 22 : 0;
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_base"), colour_get_red(f.base) / 255, colour_get_green(f.base) / 255, colour_get_blue(f.base) / 255);
        shader_set_uniform_f(shader_get_uniform(S, "u_spot"), colour_get_red(f.spot) / 255, colour_get_green(f.spot) / 255, colour_get_blue(f.spot) / 255);
        var kind = shader_get_uniform(S, "u_kind");
        shader_set_uniform_f(kind, shadow ? 2 : 1, f.seed, f.much, shadow ? 0.13 : 1);
        // tail, then the pairs of fins
        w = p[23];
        a = angle_difference(p[18].way, w.way);
        fan(w.x + dx + lengthdir_x(6, w.way), w.y + dy + lengthdir_y(6, w.way), w.way + 180 - a * 0.9, 92 * f.size, 27, 1, 1);
        for (k = -1; k <= 1; k += 2) {
            w = p[6]; b = width(0.25) * 0.8 * f.size;
            fan(w.x + dx + lengthdir_x(b, w.way + k * 90), w.y + dy + lengthdir_y(b, w.way + k * 90), w.way + k * (122 + flap * k), 50 * f.size, 30, -0.3, 1);
            w = p[14]; b = width(0.58) * 0.7 * f.size;
            fan(w.x + dx + lengthdir_x(b, w.way + k * 90), w.y + dy + lengthdir_y(b, w.way + k * 90), w.way + k * (140 - flap * k), 30 * f.size, 24, -0.3, 1);
        }
        shader_set_uniform_f(kind, shadow ? 2 : 0, f.seed, f.much, shadow ? 0.34 : 1);
        for (k = 0; k < 6; k++) {
            draw_primitive_begin(pr_trianglestrip);
            for (i = 0; i < 97; i++) {
                a = i / 4; b = min(floor(a), 23); a -= b;
                var q = p[b], r = p[b + 1], v = i / 96, wide = width(v) * f.size * out_, way = q.way + angle_difference(r.way, q.way) * a;
                sx = lengthdir_x(1, way - 90); sy = lengthdir_y(1, way - 90);
                c = heading(way);
                draw_vertex_texture_colour(lerp(q.x, r.x, a) + dx + sx * wide * (k / 3 - 1), lerp(q.y, r.y, a) + dy + sy * wide * (k / 3 - 1), v, k / 3 - 1, c, 1);
                draw_vertex_texture_colour(lerp(q.x, r.x, a) + dx + sx * wide * ((k + 1) / 3 - 1), lerp(q.y, r.y, a) + dy + sy * wide * ((k + 1) / 3 - 1), v, (k + 1) / 3 - 1, c, 1);
            }
            draw_primitive_end();
        }
        shader_reset();
    };
    static draw_petal = function(p, dx, dy, colour, colour2, alpha) {
        var i, a, r, k = 15 * p.size;
        draw_primitive_begin(pr_trianglefan);
        draw_vertex_colour(p.x + dx + lengthdir_x(-k * 0.5, p.turn), p.y + dy + lengthdir_y(-k * 0.5, p.turn), colour2, alpha);
        for (i = 0; i <= 24; i++) {
            a = i * 15;
            // pointed at its root, with a notch at its end
            r = k * (0.35 + 0.65 * power(abs(dcos(a / 2)), 0.9)) * (1 - 0.20 * power(max(0, dcos(a)), 24));
            draw_vertex_colour(p.x + dx + lengthdir_x(r, p.turn + a) * 1, p.y + dy + lengthdir_y(r, p.turn + a), colour, alpha);
        }
        draw_primitive_end();
    };
    static draw = function() {
        var i, S = shd_demo_pond;
        begin_view(false);
        gpu_set_blendenable(false);
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_light"), 0.90, 0.95, 0.93);
        shader_set_uniform_f(shader_get_uniform(S, "u_dark"), 0.52, 0.74, 0.78);
        shader_set_uniform_f(shader_get_uniform(S, "u_how"), t, 0.16, 0.42, 0.36);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_texture(0, 0, 0, 0); draw_vertex_texture(DEMO_W, 0, 1, 0); draw_vertex_texture(0, DEMO_H, 0, 1); draw_vertex_texture(DEMO_W, DEMO_H, 1, 1);
        draw_primitive_end();
        shader_reset();
        gpu_set_blendenable(true);
        gpu_set_blendmode(bm_normal);
        for (i = 2; i >= 0; i--) draw_fish(fish[i], true);
        fluids_draw(fluid);
        for (i = 2; i >= 0; i--) draw_fish(fish[i], false);
        for (i = 0; i < array_length(petals); i++) draw_petal(petals[i], 7, 10, #183048, #183048, 0.16);
        for (i = 0; i < array_length(petals); i++) draw_petal(petals[i], 0, 0, #ffe0ea, #f490b0, 1);
        end_view(0.10, 0.9, 1.10, 0.55);
    };
    static gui = function() { demo_text(210, 24, "Press: the red one comes", 17, #f0f8f8); };
    static clean = function() { free_all(undefined, []); fluids_destroy(fluid); };
}
