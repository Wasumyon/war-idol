shader_type spatial;
// The runner's ground: Io sulphur flats with a packed track down the lanes.
// Everything is drawn in world space, so the pattern stays put while the car
// drives over it. That is what makes the ground read as moving.

uniform sampler2D noise_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 flat_dark : source_color = vec3(0.17, 0.12, 0.05);
uniform vec3 flat_light : source_color = vec3(0.52, 0.42, 0.14);
uniform vec3 track_color : source_color = vec3(0.13, 0.11, 0.09);
uniform float track_half_width = 10.4;
uniform float track_edge = 2.5;
uniform float patch_size = 70.0;   // metres per repeat of the large patches
uniform float grain_size = 9.0;   // metres per repeat of the fine grain
uniform float bend_cx = 0.0;
uniform float bend_cy = 0.0;
uniform float bend_scale = 0.0;
uniform float cam_z = 0.0;
uniform bool lane_line = false;
uniform vec3 lane_color : source_color = vec3(0.22, 0.22, 0.24);
// ROUTE LOCKED (route_lock.gd): the lane lines draw in from the rig forward and glow in the
// visor colour. reveal_len < 0 means fully drawn and unlocked-looking (the normal state).
uniform float reveal_origin_z = 0.0;
uniform float reveal_len = -1.0;
uniform vec3 lock_color : source_color = vec3(0.45, 1.0, 0.55);
uniform float lock_mix = 0.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = max(0.0, cam_z - world_pos.z);
	vec3 offset = vec3(bend_cx * d * d, bend_cy * d * d, 0.0) * bend_scale;
	if (bend_scale != 0.0) {
		VERTEX = (inverse(MODEL_MATRIX) * vec4(world_pos + offset, 1.0)).xyz;
	}
}

void fragment() {
	vec2 p = world_pos.xz;
	float patches = texture(noise_tex, p / patch_size).r;
	float grain = texture(noise_tex, p / grain_size + vec2(0.37, 0.11)).r;
	float tone = smoothstep(0.25, 0.75, patches) * 0.7 + smoothstep(0.3, 0.7, grain) * 0.3;
	vec3 flats = mix(flat_dark, flat_light, tone);

	// Packed track under the lanes, with a ragged edge and tyre-worn streaks.
	float edge = track_half_width + (grain - 0.5) * 1.6;
	float on_track = 1.0 - smoothstep(edge, edge + track_edge, abs(p.x));
	float streak = texture(noise_tex, vec2(p.x / 3.0, p.y / 60.0)).r;
	vec3 track = track_color * (0.75 + 0.5 * streak);

	ALBEDO = mix(flats, track, on_track);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
	if (lane_line) {
		if (reveal_len >= 0.0 && reveal_origin_z - world_pos.z > reveal_len) {
			discard;
		}
		ALBEDO = mix(lane_color, lock_color, lock_mix);
		EMISSION = lock_color * lock_mix * 1.2;
		SPECULAR = 0.5;
	}
}
