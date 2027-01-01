// The demo's pages.

#macro DEMO_LINE "Smoke, fire and ink that flow around walls and answer to what moves. All drawn by the graphics card, in GML and shaders."

function demo_pages() {
    return [
        { name: "dragon", title: "The dragon", make: function() { return new PageDragon(); } },
        { name: "tunnel", title: "A car in the wind tunnel", make: function() { return new PageTunnel(); } },
        { name: "blaze", title: "Fire that spreads, and water", make: function() { return new PageBlaze(); } },
        { name: "tower", title: "A tower of glasses", make: function() { return new PageTower(); } },
        { name: "koi", title: "Koi made of ink", make: function() { return new PageKoi(); } },
        { name: "ink", title: "Ink in water", make: function() { return new PageInk(); } },
        { name: "fog", title: "A player in the fog", make: function() { return new PageFog(); } },
        { name: "torches", title: "Torches, wind and explosions", make: function() { return new PageTorches(); } },
        { name: "liquid", title: "Liquid that fills and pours", make: function() { return new PageLiquid(); } }
    ];
}

/// A soft gradient from top to bottom.
function demo_shade(x1, y1, x2, y2, top, bottom) {
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_colour(x1, y1, top, 1); draw_vertex_colour(x2, y1, top, 1);
    draw_vertex_colour(x1, y2, bottom, 1); draw_vertex_colour(x2, y2, bottom, 1);
    draw_primitive_end();
}

/// A light that is brightest in the middle.
function demo_light(x, y, r, colour, alpha) {
    gpu_set_blendmode(bm_add);
    draw_primitive_begin(pr_trianglefan);
    draw_vertex_colour(x, y, colour, alpha);
    for (var i = 0; i <= 40; i++) draw_vertex_colour(x + dcos(i * 9) * r, y + dsin(i * 9) * r, c_black, 0);
    draw_primitive_end();
    gpu_set_blendmode(bm_normal);
}
