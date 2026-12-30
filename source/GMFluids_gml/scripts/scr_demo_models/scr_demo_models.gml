// Models for the showcase, all made here in code. Position, normal, colour, and what it is made of (see shd_demo_model).

/// A smooth surface from a function f(u, v) that returns [x, y, z], u and v from 0 to 1. paint(u, v) returns a colour, or is a colour.
function demo_patch(b, nu, nv, f, paint, kind = 0, number = 0, flip = false) {
    var i, j, k, p = [], n = [], c = [], u, v, a, q, r, e = 0.02, ax, ay, az, bx, by, bz, nx, ny, nz, l, order = [0, 1, 2, 2, 1, 3];
    for (j = 0; j <= nv; j++) for (i = 0; i <= nu; i++) {
        u = i / nu; v = j / nv;
        a = f(u, v);
        // at a pole the point itself gives no direction: look a little beside it
        var u1 = clamp(u, e, 1 - e), v1 = clamp(v, e, 1 - e);
        q = f(u1 - e, v1); r = f(u1 + e, v1);
        ax = r[0] - q[0]; ay = r[1] - q[1]; az = r[2] - q[2];
        q = f(u1, v1 - e); r = f(u1, v1 + e);
        bx = r[0] - q[0]; by = r[1] - q[1]; bz = r[2] - q[2];
        nx = ay * bz - az * by; ny = az * bx - ax * bz; nz = ax * by - ay * bx;
        l = sqrt(nx * nx + ny * ny + nz * nz);
        l = l * 1000000 > 0.001 ? (flip ? -1 : 1) / l : 0;
        array_push(p, a);
        array_push(n, [nx * l, ny * l, nz * l]);
        array_push(c, is_real(paint) ? paint : paint(u, v));
    }
    for (j = 0; j < nv; j++) for (i = 0; i < nu; i++) for (k = 0; k < 6; k++) {
        q = j * (nu + 1) + i + (order[k] & 1) + (order[k] >> 1) * (nu + 1);
        a = p[q]; r = n[q];
        vertex_position_3d(b, a[0], a[1], a[2]);
        vertex_normal(b, r[0], r[1], r[2]);
        vertex_colour(b, c[q], 1);
        vertex_texcoord(b, kind, array_length(a) > 3 ? a[3] : number);
    }
}

/// A round pole from one point to another.
function demo_pole(b, x1, y1, z1, x2, y2, z2, r1, r2, paint, kind = 0, number = 0, sides = 8) {
    var dx = x2 - x1, dy = y2 - y1, dz = z2 - z1, l = sqrt(dx * dx + dy * dy + dz * dz);
    dx /= l; dy /= l; dz /= l;
    var ax = abs(dz) < 0.9 ? -dy : 0, ay = abs(dz) < 0.9 ? dx : -dz, az = abs(dz) < 0.9 ? 0 : dy, q = sqrt(ax * ax + ay * ay + az * az);
    ax /= q; ay /= q; az /= q;
    demo_patch(b, sides, 1, method({ x1: x1, y1: y1, z1: z1, ax: ax, ay: ay, az: az, bx: dy * az - dz * ay, by: dz * ax - dx * az, bz: dx * ay - dy * ax, dx: dx * l, dy: dy * l, dz: dz * l, r1: r1, r2: r2 }, function(u, v) {
        var c = dcos(u * 360), s = dsin(u * 360), r = lerp(r1, r2, v);
        return [x1 + dx * v + (ax * c + bx * s) * r, y1 + dy * v + (ay * c + by * s) * r, z1 + dz * v + (az * c + bz * s) * r];
    }), paint, kind, number);
}

/// A box, turned by nothing.
function demo_box(b, x1, y1, z1, x2, y2, z2, colour, kind = 0, number = 0) {
    static sides = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]];
    static ends = [[-1, -1], [1, -1], [-1, 1], [-1, 1], [1, -1], [1, 1]];
    var i, k, s, e, px, py, pz, mx = (x1 + x2) / 2, my = (y1 + y2) / 2, mz = (z1 + z2) / 2, hx = (x2 - x1) / 2, hy = (y2 - y1) / 2, hz = (z2 - z1) / 2;
    for (i = 0; i < 6; i++) {
        s = sides[i];
        for (k = 0; k < 6; k++) {
            e = ends[k];
            if (s[0] != 0) { px = s[0]; py = e[0]; pz = e[1]; }
            else if (s[1] != 0) { px = e[0]; py = s[1]; pz = e[1]; }
            else { px = e[0]; py = e[1]; pz = s[2]; }
            vertex_position_3d(b, mx + px * hx, my + py * hy, mz + pz * hz);
            vertex_normal(b, s[0], s[1], s[2]);
            vertex_colour(b, colour, 1);
            vertex_texcoord(b, kind, kind == 1 ? (my + py * hy) * 4 + (mz + pz * hz) * 4 * abs(s[1]) : number);
        }
    }
}

/// Soft noise that is the same everywhere.
function demo_noise(x, y) {
    static dice = function(i, j) {
        var h = ((i * 374761 + j * 668265) mod 1000003 + 1000003) mod 1000003;
        h = (h * h + 7919) mod 1000003;
        h = (h * h + 104729) mod 1000003;
        return h / 1000003;
    };
    var i = floor(x), j = floor(y), u = x - i, v = y - j;
    u = u * u * (3 - 2 * u); v = v * v * (3 - 2 * v);
    return lerp(lerp(dice(i, j), dice(i + 1, j), u), lerp(dice(i, j + 1), dice(i + 1, j + 1), u), v);
}

/// A list of numbers that look random, the same each time.
function DemoDice(_seed) constructor {
    seed = _seed;
    static roll = function(low = 0, high = 1) { seed = (seed * 16807) mod 2147483647; return low + (high - low) * seed / 2147483647; };
}

function demo_ball(b, x, y, z, r, rz, colour, kind = 0, rough = 0, sides = 8) {
    demo_patch(b, sides, max(4, sides div 2), method({ x: x, y: y, z: z, r: r, rz: rz, rough: rough }, function(u, v) {
        var a = u * 360, e = v * 180 - 90, c = dcos(e), k = 1 + (demo_noise(x * 3 + dcos(a) * c * 2 + 90, y * 3 + dsin(a) * c * 2 + dsin(e) * 2 + 90) - 0.5) * rough;
        return [x + dcos(a) * c * r * k, y + dsin(a) * c * r * k, z + dsin(e) * rz * k];
    }), colour, kind);
}

/// Runs build(buffer) and returns the finished buffer.
function demo_model(build) {
    static format = undefined;
    if (is_undefined(format)) {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        format = vertex_format_end();
    }
    var b = vertex_create_buffer();
    vertex_begin(b, format);
    build(b);
    vertex_end(b);
    vertex_freeze(b);
    return b;
}

/// A body along x from rings [x, height of its middle, half width, half height]; paint(along 0 to 1, up -1 to 1, ring's side) returns a colour. fur is how long its hair is.
function demo_loft(b, rings, paint, fur, sides = 20, steps = 28, kind = 1) {
    demo_patch(b, sides, steps, method({ rings: rings }, function(u, v) {
        var n = array_length(rings) - 1, t = clamp(v, 0, 1) * n, i = min(floor(t), n - 1), s = t - i, a = rings[max(0, i - 1)], p = rings[i], q = rings[i + 1], d = rings[min(n, i + 2)], r = [], k;
        for (k = 0; k < 4; k++) r[k] = 0.5 * (2 * p[k] + (q[k] - a[k]) * s + (2 * a[k] - 5 * p[k] + 4 * q[k] - d[k]) * s * s + (3 * p[k] - a[k] - 3 * q[k] + d[k]) * s * s * s);
        return [r[0], dcos(u * 360) * max(0, r[2]), r[1] + dsin(u * 360) * max(0, r[3])];
    }), is_real(paint) ? paint : method({ paint: paint }, function(u, v) { return paint(v, dsin(u * 360), dcos(u * 360)); }), kind, fur, true);
}
