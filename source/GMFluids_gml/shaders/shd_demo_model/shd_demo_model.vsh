attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;     // what it is made of, and a number for that
varying vec3 v_world;
varying vec3 v_normal;
varying vec4 v_colour;
varying vec2 v_kind;
varying vec3 v_local;
void main()
{
    v_local = in_Position;
    vec4 w = gm_Matrices[MATRIX_WORLD] * vec4(in_Position, 1.0);
    v_world = w.xyz;
    v_normal = (gm_Matrices[MATRIX_WORLD] * vec4(in_Normal, 0.0)).xyz;
    v_colour = in_Colour;
    v_kind = in_TextureCoord;
    gl_Position = gm_Matrices[MATRIX_PROJECTION] * (gm_Matrices[MATRIX_VIEW] * w);
}
