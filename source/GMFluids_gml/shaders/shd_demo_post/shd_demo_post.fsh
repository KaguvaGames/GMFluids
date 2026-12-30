// The last touch: glow, hot air, and darker corners.
precision highp float;
varying vec2 v_at;
uniform sampler2D u_glow;
uniform sampler2D u_heat;       // the wide light: where it is strong the air trembles
uniform vec4 u_grade;           // glow, contrast, corners, time
uniform float u_shake;
void main()
{
    vec2 at = v_at;
    float hot = texture2D(u_heat, v_at).r;
    at += vec2(sin(v_at.y * 90.0 - u_grade.w * 9.0 + v_at.x * 40.0), cos(v_at.x * 80.0 + u_grade.w * 7.0)) * 0.0016 * clamp(hot, 0.0, 1.0) * u_shake;
    vec3 c = texture2D(gm_BaseTexture, clamp(at, 0.001, 0.999)).rgb + texture2D(u_glow, v_at).rgb * u_grade.x;
    c = c * (1.0 + c * 0.10) / (1.0 + c * 0.30) * 1.12;
    c = mix(vec3(0.25), c, u_grade.y);
    vec2 q = v_at - 0.5;
    c *= 1.0 - dot(q, q) * u_grade.z;
    gl_FragColor = vec4(c, 1.0);
}
