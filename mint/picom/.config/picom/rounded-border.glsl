#version 330
// Rounded corners that keep the i3 border.
//
// picom clips windows to corner-radius, but i3 draws a square border, so
// the border vanished exactly where the corner curves. In each corner this
// paints a BORDER-wide band along the arc in the border's own colour,
// sampled from the middle of the window's left edge (always i3's border),
// so focused/unfocused colours and pywal changes follow automatically.
//
// Loaded only under i3 (see ~/.local/bin/picom-supervise).

in vec2 texcoord;
uniform sampler2D tex;
uniform float corner_radius;

vec4 default_post_processing(vec4 c);

// Must match the i3 border width. The Settings app (i3mod > Windows) rewrites
// this one line when the width changes; 0 turns the corner painting off.
const float BORDER = 2.0;

vec4 window_shader() {
    vec4 c = texelFetch(tex, ivec2(texcoord), 0);
    vec2 size = vec2(textureSize(tex, 0));
    float r = corner_radius;

    if (BORDER > 0.0 && r > BORDER && size.x > 2.0 * r && size.y > 2.0 * r) {
        // Nearest point of the inner rectangle; non-zero on both axes only
        // inside one of the four corner squares.
        vec2 centre = clamp(texcoord, vec2(r), size - vec2(r));
        vec2 d = texcoord - centre;
        if (d.x != 0.0 && d.y != 0.0) {
            vec4 border = texelFetch(tex, ivec2(0, int(size.y * 0.5)), 0);
            float t = smoothstep(r - BORDER - 1.0, r - BORDER, length(d));
            c = mix(c, border, t);
        }
    }
    // Opacity, dimming and the rounded clip itself.
    return default_post_processing(c);
}
