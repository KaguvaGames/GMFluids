// Written by tools/gen_shaders.py: change it there
precision highp float;
varying vec2 v_at;
varying vec4 v_colour;
void main()
{
    vec2 p = v_at * 2.0 - 1.0;
    float a = max(0.0, 1.0 - dot(p, p));
    a *= a;
    gl_FragColor = vec4(v_colour.rgb * v_colour.a * a, v_colour.a * a);
}
