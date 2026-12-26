shader_type canvas_item;
// Layered dirt system: the art stays untouched, the player paints into mask
// textures that mix grime, corrosion, foam and polish on top of it.
render_mode blend_mix;

uniform sampler2D mask_mud : filter_linear, repeat_disable;
uniform sampler2D mask_rust : filter_linear, repeat_disable;
uniform sampler2D mask_foam : filter_linear, repeat_disable;
uniform sampler2D mask_polish : filter_linear, repeat_disable;
uniform sampler2D dirt_map : filter_linear, repeat_disable;
uniform sampler2D rust_map : filter_linear, repeat_disable;
uniform sampler2D grime_tex : filter_linear, repeat_enable;
uniform sampler2D rust_tex : filter_linear, repeat_enable;
uniform sampler2D foam_tex : filter_linear, repeat_enable;
uniform sampler2D bubble_tex : filter_linear, repeat_enable;

uniform float grime_amount : hint_range(0.0, 1.5) = 0.8;
uniform float rust_amount : hint_range(0.0, 1.5) = 0.6;
uniform float shine : hint_range(0.0, 1.0) = 0.0;
uniform vec3 rust_tint = vec3(1.0, 1.0, 1.0);
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform float round_mask : hint_range(0.0, 0.3) = 0.0;

varying vec2 uv_coord;

void vertex() {
	uv_coord = UV;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	if (base.a < 0.02) {
		COLOR = vec4(base.rgb, base.a);
	} else {
		vec3 col = base.rgb;

		// --- grime / mud -------------------------------------------------
		float dm = clamp(texture(dirt_map, UV).a * 1.65, 0.0, 1.0);
		float mud = clamp(dm * (1.0 - texture(mask_mud, UV).r), 0.0, 1.0) * grime_amount;
		vec3 gtex = texture(grime_tex, UV * vec2(1.7, 1.45)).rgb;
		gtex = mix(gtex, texture(grime_tex, UV * vec2(0.62, 0.55) + vec2(0.3, 0.6)).rgb, 0.45);
		float glum = dot(gtex, vec3(0.299, 0.587, 0.114));
		float gshade = mix(0.45, 1.25, clamp(glum * 1.6, 0.0, 1.0));
		vec3 mud_col = mix(vec3(0.19, 0.14, 0.09), vec3(0.52, 0.43, 0.3), gshade);
		col = mix(col, col * 0.32 + mud_col * 0.78, clamp(mud * 1.25, 0.0, 1.0));

		// --- corrosion / stains -----------------------------------------
		float rm = texture(rust_map, UV).a;
		float rust = clamp(rm * (1.0 - texture(mask_rust, UV).r), 0.0, 1.0) * rust_amount;
		vec3 rtex = texture(rust_tex, UV * vec2(3.2, 2.8)).rgb * rust_tint;
		rtex = mix(rtex, rtex * vec3(0.85, 0.55, 0.3), 0.55);
		col = mix(col, rtex, clamp(rust * 1.1, 0.0, 1.0));
		col *= mix(1.0, 0.86, clamp(rust * 0.8, 0.0, 1.0));

		// --- polishing ----------------------------------------------------
		float pol = texture(mask_polish, UV).r;
		col = mix(col, col * 1.12 + vec3(0.05, 0.045, 0.035), pol * 0.55);
		float sweep = sin((UV.x + UV.y * 0.35) * 26.0 + TIME * 0.6) * 0.5 + 0.5;
		col += vec3(1.0, 0.98, 0.92) * pow(sweep, 6.0) * pol * 0.14;

		// --- water gloss ---------------------------------------------------
		float wet = wetness * texture(mask_mud, UV).r * (1.0 - pol);
		vec2 cell = UV * vec2(86.0, 57.0) - vec2(0.0, TIME * 0.38);
		vec2 seed = fract(sin(mat2(vec2(43.7, 89.3), vec2(52.1, 14.8)) * floor(cell)) * 4375.5);
		float beads = (1.0 - smoothstep(0.035, 0.17, length(fract(cell) - (0.18 + seed * 0.64)))) * seed.x;
		col = mix(col, col * 0.91 + vec3(0.015,0.036,0.056) + beads*0.38, wet);

		// --- foam on top ----------------------------------------------------
		float fm = texture(mask_foam, UV).r;
		if (fm > 0.01) {
			vec2 fuv = UV * vec2(1.35, 1.2);
			float fa = texture(bubble_tex, fuv).r;
			float fb = texture(bubble_tex, fuv * 0.61 + vec2(0.21, 0.37)).r;
			float bubbles = clamp(max(fa, fb * 0.9), 0.0, 1.0);
			float body = smoothstep(0.18, 0.62, bubbles);
			float suds = texture(foam_tex, fuv - vec2(0.0,TIME*0.018)).a;
			vec3 foam_col = mix(vec3(0.63,0.74,0.8), vec3(1.0), max(body,suds));
			float edge = smoothstep(0.0, 0.35, fm) * (1.0 - smoothstep(0.72, 1.0, fm) * 0.15);
			col = mix(col, foam_col, clamp(fm, 0.0, 1.0) * 0.88 * edge);
		}

		// gentle edge shading so the body keeps its volume
		float edge = smoothstep(0.0, 0.06, UV.x) * smoothstep(0.0, 0.06, 1.0 - UV.x);
		col *= mix(0.9, 1.0, edge);

		float a = base.a;
		if (round_mask > 0.001) {
			vec2 p = abs(UV - 0.5) * 2.0 - (vec2(1.0) - vec2(round_mask));
			float d = length(max(p, vec2(0.0))) - round_mask;
			a *= 1.0 - smoothstep(-0.012, 0.012, d);
			col *= mix(0.82, 1.0, smoothstep(0.0, 0.35, 1.0 - length(UV - 0.5) * 1.35));
		}

		COLOR = vec4(col, a);
	}
}
