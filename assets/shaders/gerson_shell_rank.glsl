extern vec3 enamel;

vec4 effect(vec4 color, Image texture, vec2 uv, vec2 screen)
{
    vec4 pixel = Texel(texture, uv);
    if (pixel.g > 0.4 && pixel.r < 0.1 && pixel.b < 0.1) {
        pixel.rgb = enamel * pixel.g;
    }
    return color * pixel;
}
