shader_type canvas_item;

const float TWO_PI = 6.28318530718;

const float SCALE = 3.0;
const float SCALE_INVERSE = 1.0 / SCALE; 

// Level of depth
const float DEFAULT_SCREEN_TEXTURE_LOD = 0.0;

const float ALPHA_THRESHOLD = 0.1;

uniform float amplitude = 2.0;

uniform float wavelength_in_pixels = 32.0;

// In seconds ?
uniform float phase_speed = 0.65;

uniform float mix_alpha = 0.25;

void fragment() {
	vec2 screen_uv = SCREEN_UV;
	
	// A * sin(2 pi * screen_uv,y * (1 / (wavelength in pixels * SCREEN_PIXEL_SIZE.y)))
	// Multiplied by 2 pi so that the uv, which normally goes from [0,0] to [0,1], goes from [0,0] to [0, 2 pi]
	// The result of sin() is a value between 0 and A
	// The result must be "normalized" into a number of fixed steps for displacement
	float offset = SCALE * amplitude * sin(SCALE_INVERSE * (phase_speed * TIME + screen_uv.y * TWO_PI) / (wavelength_in_pixels * SCREEN_PIXEL_SIZE.y));
	
	// offset goes from 0 to A. If A = 5, then floor() will return integer values between [0, A]
	screen_uv.x = clamp(0.0, screen_uv.x + SCREEN_PIXEL_SIZE.x * floor(offset), 1.0);
	
	vec4 current_color = texture(TEXTURE, UV);
	
	// mix(current color, screen color, mix alpha)
	COLOR = mix(current_color, textureLod(SCREEN_TEXTURE, screen_uv, DEFAULT_SCREEN_TEXTURE_LOD), mix_alpha);
	COLOR.a = current_color.a;
}