// The examples: one for each thing the extension does.

/// Ink that falls into clear water, words of ink, and a hand that stirs.
function PageInk() : DemoScene() constructor {
    film_seconds = 12; shot_frames = 260;
    fluid = fluids_create(0, 0, DEMO_W, DEMO_H, { cell: 4, fine: 4, open: [] });
    fluids_preset(fluid, "ink");
    with (fluid) { weight = 34; swirl = 2.5; calm = 0.88; fade_seconds = 14; solid = 0.85; shade = 0.07; light_direction = 115; light_colour = #ffffff; dark_colour = #8890b8; }
    colours = [ #f01868, #1858f0, #ffb000, #08b098, #8828e0, #ff5018 ];
    next = 0; count = 0; lx = 0; ly = 0; was = false; pours = [];
    demo_button(1000, 660, 260, "Write something", method(self, function() {
        var words = ["INK", "Hello", "GMFluids"];
        text = words[count mod 3];
        fluids_paint(fluid, method(self, function() { draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_font(fnt_demo); draw_text_transformed_colour(640, 330, text, 6, 6, 0, #1858f0, #8828e0, #f01868, #1858f0, 1); draw_set_halign(fa_left); draw_set_valign(fa_top); }));
        count++;
    }));
    demo_button(780, 660, 200, "Clear water", method(self, function() { fluids_clear(fluid); pours = []; }));
    static step = function(dt) {
        var D = global.demo, i, p, k;
        t += dt;
        if (D.held && !D.over_ui) {
            if (was) {
                fluids_push(fluid, D.mx, D.my, 34, (D.mx - lx) / max(dt, 0.001), (D.my - ly) / max(dt, 0.001));
                fluids_add(fluid, D.mx, D.my, 14, { colour: colours[count mod 6], amount: 0.6 });
            }
            else { count++; }
            was = true; next = t + 3;
        }
        else {
            was = false;
            if (t > next) { array_push(pours, { x: 130 + (count * 397) mod 1020, left: 1.7, all_: 1.7, colour: colours[count mod 6], r: 15 + (count * 7) mod 12 }); count++; next = t + 0.62; }
        }
        lx = D.mx; ly = D.my;
        for (i = array_length(pours) - 1; i >= 0; i--) {
            p = pours[i];
            p.left -= dt;
            k = clamp(p.left / 0.5, 0, 1) * clamp((p.all_ - p.left) / 0.15, 0, 1);
            // the stream trembles a little: that makes it curl
            fluids_add(fluid, p.x + 5 * dsin(t * 420 + p.x), 14, p.r * (0.6 + 0.4 * k), { colour: p.colour, amount: 0.95 * k, vx: 30 * dsin(t * 530 + p.x * 3), vy: 400 * k, push: 0.55 });
            if (p.left <= 0) array_delete(pours, i, 1);
        }
        fluids_update(fluid, dt);
    };
    static draw = function() {
        var S = shd_demo_pond;
        begin_view(false);
        gpu_set_blendenable(false);
        shader_set(S);
        shader_set_uniform_f(shader_get_uniform(S, "u_light"), 0.99, 0.99, 0.98);
        shader_set_uniform_f(shader_get_uniform(S, "u_dark"), 0.66, 0.78, 0.88);
        shader_set_uniform_f(shader_get_uniform(S, "u_how"), t, 0, 0.5, 0.30);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_texture(0, 0, 0, 0); draw_vertex_texture(DEMO_W, 0, 1, 0); draw_vertex_texture(0, DEMO_H, 0, 1); draw_vertex_texture(DEMO_W, DEMO_H, 1, 1);
        draw_primitive_end();
        shader_reset();
        fluids_draw(fluid);
        end_view(0.06, 0.95, 1.12, 0.35);
    };
    static gui = function() { demo_text(210, 24, "Drag to stir and to pour", 17, #ffffff); };
    static clean = function() { free_all(undefined, []); fluids_destroy(fluid); };
}

/// Somebody runs and jumps through fog; a chimney smokes. Walls are drawn into the fluid as they are drawn on the screen.
function PageFog() : DemoPage() constructor {
    film_seconds = 12; shot_frames = 240;
    fluid = fluids_create(0, 0, DEMO_W, DEMO_H, { cell: 6, open: ["top", "left", "right"] });
    fluids_preset(fluid, "fog");
    fluid.solid = 0.6; fluid.light_colour = #ffe8c8; fluid.dark_colour = #68789c; fluid.light_direction = 120;
    blocks = [[0, 610, 1280, 720], [250, 470, 520, 500], [640, 380, 860, 410], [980, 500, 1110, 610], [1180, 300, 1230, 610]];
    static draw_blocks = function() {
        for (var i = 0; i < array_length(blocks); i++) { var b = blocks[i]; draw_rectangle_colour(b[0], b[1], b[2], b[3], #26303c, #26303c, #141a22, #141a22, false); }
    };
    fluids_set_walls(fluid, method(self, draw_blocks));
    px = 120; py = 580; vx = 0; vy = 0; ground = true; face = 1; t = 0; run = 0; auto_ = 1;
    static hit = function(x, y) {
        for (var i = 0; i < array_length(blocks); i++) { var b = blocks[i]; if (x > b[0] - 16 && x < b[2] + 16 && y > b[1] - 26 && y < b[3] + 26) return true; }
        return false;
    };
    static step = function(dt) {
        var D = global.demo, go = 0, jump = false, n;
        t += dt;
        if (keyboard_check(vk_left)) go = -1;
        if (keyboard_check(vk_right)) go = 1;
        if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(vk_space)) jump = true;
        if (D.held && !D.over_ui) { go = abs(D.mx - px) > 24 ? sign(D.mx - px) : 0; jump = D.my < py - 90; }
        else if (go == 0 && !jump) {
            // nobody plays: it runs by itself
            go = auto_;
            if (px > 930) auto_ = -1;
            if (px < 60) auto_ = 1;
            jump = frac(t * 0.8) < dt * 0.8;
        }
        vx = lerp(vx, go * 330, 1 - exp(-dt * 10));
        vy += 1500 * dt;
        if (jump && ground) vy = -760;
        if (go != 0) face = go;
        n = px + vx * dt;
        if (!hit(n, py)) px = clamp(n, 20, 1260); else vx = 0;
        n = py + vy * dt;
        ground = false;
        if (!hit(px, n)) py = n; else { if (vy > 0) { ground = true; if (vy > 500) fluids_burst(fluid, px, py + 20, 26, { burst: 260 }); } vy = 0; }
        run += abs(vx) * dt;
        // fog comes in low from the left and right, smoke from the chimney
        fluids_add(fluid, 10, 560, 60, { colour: #c8d4e4, amount: 0.5, vx: 60, vy: 0, push: 0.3 });
        fluids_add(fluid, 900, 570, 50, { colour: #c8d4e4, amount: 0.4, vx: -40, vy: 0, push: 0.3 });
        fluids_add(fluid, 740, 360, 40, { colour: #c8d4e4, amount: 0.25 });
        fluids_add(fluid, 1205, 290, 20, { colour: #50484c, amount: 0.8, heat: 0.04, vx: 0, vy: -190 });
        fluids_push(fluid, px, py, 30, vx * 1.1, vy * 0.8);
        fluids_update(fluid, dt);
    };
    static draw = function() {
        demo_shade(0, 0, DEMO_W, DEMO_H, #1c2c50, #e09070);
        demo_light(980, 420, 420, #ffb070, 0.7);
        draw_circle_colour(980, 420, 60, #fff0d0, #ffd8a0, false);
        draw_primitive_begin(pr_trianglestrip);
        for (var i = 0; i <= 64; i++) { draw_vertex_colour(i * 20, 520 - 70 * dsin(i * 13) - 40 * dsin(i * 31 + 40), #4c4c78, 1); draw_vertex_colour(i * 20, 720, #6c5070, 1); }
        draw_primitive_end();
        draw_blocks();
        // the runner
        var b = abs(dsin(run * 1.6)) * (ground ? 5 : 0), i, s;
        for (i = 0; i < 2; i++) { s = dsin(run * 1.6 + i * 180) * (ground ? 14 : 8); draw_line_width_colour(px - 3 + i * 6, py + 6, px + s, py + 25 - max(0, dcos(run * 1.6 + i * 180)) * 6, 7, #e8e0d0, #e8e0d0); }
        draw_circle_colour(px, py - 6 - b, 17, #f05848, #c83038, false);
        draw_circle_colour(px + face * 8, py - 10 - b, 5.5, c_white, c_white, false);
        draw_circle_colour(px + face * 10, py - 10 - b, 2.5, #201820, #201820, false);
        fluids_draw(fluid);
    };
    static gui = function() { demo_text(210, 24, "Arrow keys and space, or press where to go", 17, #f0e8e0); };
    static clean = function() { fluids_destroy(fluid); };
}

/// Fire. The wind blows all of it, a press explodes.
function PageTorches() : DemoPage() constructor {
    film_seconds = 12; shot_frames = 200;
    fluid = fluids_create(0, 0, DEMO_W, DEMO_H, { cell: 6 });
    fluids_preset(fluid, "fire");
    torches = [260, 640, 1020];
    t = 0; wind = 0; last = 0;
    static draw_shelves = function() {
        for (var i = 0; i < 3; i++) draw_rectangle_colour(torches[i] - 90, 250, torches[i] + 90, 268, #3a3230, #3a3230, #201a1a, #201a1a, false);
        draw_rectangle_colour(0, 700, 1280, 720, #201a1a, #201a1a, #100c0c, #100c0c, false);
    };
    fluids_set_walls(fluid, method(self, draw_shelves));
    demo_slider(900, 668, 340, "Wind", -1, 1, 0, method(self, function(v) { wind = v; }));
    static step = function(dt) {
        var D = global.demo, i;
        t += dt;
        fluid.wind_x = wind * 900;
        for (i = 0; i < 3; i++) fluids_add(fluid, torches[i] + dsin(t * 500 + i * 90) * 3, 500, 24, { heat: 0.85, vx: 0, vy: -150, push: 0.4 });
        if ((D.held && !D.over_ui && t > last + 0.25) || (!D.held && t > last + 3)) {
            var fx = D.held ? D.mx : 450 + 380 * frac(t * 0.37), fy = D.held ? D.my : 420;
            fluids_burst(fluid, fx, fy, 50, { heat: 1, burst: 1400, colour: #403830, amount: 0.4 });
            last = t;
        }
        fluids_update(fluid, dt);
    };
    static draw = function() {
        demo_shade(0, 0, DEMO_W, DEMO_H, #181420, #2c2028);
        for (var i = 0; i < 3; i++) {
            demo_light(torches[i], 440, 330 + 12 * dsin(t * 700 + i * 50), #a04818, 0.6);
            draw_line_width_colour(torches[i], 700, torches[i], 515, 14, #40281c, #785030);
            draw_rectangle_colour(torches[i] - 15, 505, torches[i] + 15, 524, #60606c, #60606c, #303038, #303038, false);
        }
        draw_shelves();
        fluids_draw(fluid);
    };
    static gui = function() { demo_text(210, 24, "Press anywhere for an explosion", 17, #f0e0d0); };
    static clean = function() { fluids_destroy(fluid); };
}

/// GameMaker's own physics particles, drawn as one liquid.
function PageLiquid() : DemoPage() constructor {
    film_seconds = 14; shot_frames = 420;
    t = 0; beat = false; walls = [];
    liquid = fluids_liquid_create(0, 0, DEMO_W, DEMO_H, 0.75);
    drop = fluids_liquid_drop();
    physics_world_create(1 / 32);
    physics_world_gravity(0, 22);
    physics_world_update_iterations(8);
    physics_particle_set_radius(6);
    physics_particle_set_density(1);
    physics_particle_set_damping(0.4);
    physics_particle_set_max_count(2200);
    static wall = function(x1, y1, x2, y2, thick) {
        var a = instance_create_depth((x1 + x2) / 2, (y1 + y2) / 2, 0, obj_wall), f = physics_fixture_create(), l = point_distance(x1, y1, x2, y2);
        physics_fixture_set_box_shape(f, l / 2, thick / 2);
        physics_fixture_set_density(f, 0);
        physics_fixture_set_friction(f, 0.1);
        physics_fixture_bind(f, a);
        physics_fixture_delete(f);
        with (a) phy_rotation = -point_direction(x1, y1, x2, y2);
        array_push(walls, { one: a, x1: x1, y1: y1, x2: x2, y2: y2, thick: thick });
    };
    // three glasses under each other
    static glass = function(x, y, w, h) { wall(x - w / 2, y - h, x - w / 2 + 16, y, 10); wall(x + w / 2, y - h, x + w / 2 - 16, y, 10); wall(x - w / 2 + 12, y, x + w / 2 - 12, y, 12); };
    glass(640, 330, 230, 130);
    glass(400, 640, 300, 190);
    glass(880, 640, 300, 190);
    wall(0, 716, 1280, 716, 12);
    colours = [ #2880e8, #e83858 ];
    static step = function(dt) {
        t += dt;
        var D = global.demo, i, side, n = physics_particle_count();
        beat = !beat;
        if (beat && (n < 1500 || (D.held && n < 2150))) for (i = 0; i < 2; i++) {
            side = D.held && !D.over_ui ? -1 : i;
            if (side < 0) physics_particle_create(phy_particle_flag_water, D.mx + i * 9, D.my, random_range(-0.3, 0.3), 4, c_white, 1, 1 + floor(t * 0.5) mod 2);
            else physics_particle_create(phy_particle_flag_water, i == 0 ? 575 : 705, 40, random_range(-0.2, 0.2), 5, c_white, 1, 1 + i);
        }
    };
    static draw = function() {
        demo_shade(0, 0, DEMO_W, DEMO_H, #f4ece0, #d0dce4);
        fluids_liquid_draw(liquid, method(self, function() { for (var i = 0; i < 2; i++) physics_particle_draw_ext(phy_particle_flag_water, 1 + i, drop, 0, 0.5, 0.5, 0, colours[i], 1); }));
        for (var i = 0; i < array_length(walls); i++) { var w = walls[i]; draw_line_width_colour(w.x1, w.y1, w.x2, w.y2, w.thick, #405060, #506478); }
    };
    static gui = function() {
        demo_text(210, 24, "Press to pour", 17, #203040);
        demo_text(24, 680, string(physics_particle_count()) + " drops", 17, #203040);
    };
    static clean = function() {
        physics_particle_delete_region_box(640, 360, 4000, 4000);
        with (obj_wall) instance_destroy();
        fluids_liquid_destroy(liquid);
    };
}
