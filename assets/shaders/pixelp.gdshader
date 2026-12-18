shader_type canvas_item;
render_mode blend_disabled;

uniform float pixelation : hint_range(0.001, 0.1) = 0.01;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_nearest;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    vec2 viewport_size = 1.0 / SCREEN_PIXEL_SIZE;
    float aspect = viewport_size.x / viewport_size.y;
    vec2 pixel_size = vec2(pixelation / aspect, pixelation);

    vec2 coord = (floor(SCREEN_UV / pixel_size) + 0.5) * pixel_size;
    coord = clamp(coord, vec2(0.0), vec2(1.0));

    vec4 pixelated = textureLod(SCREEN_TEXTURE, coord, 0.0);
    vec4 original  = textureLod(SCREEN_TEXTURE, SCREEN_UV, 0.0);

  
    COLOR = mix(original, pixelated, opacity);
}