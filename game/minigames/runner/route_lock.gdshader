shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
// The shoulder X's of the ROUTE LOCKED visor overlay: flat marks on the ground outside the
// lanes, in the visor colour. Same world-space bend as the ground, so they follow the road.

uniform vec3 lock_color : source_color = vec3(0.45, 1.0, 0.55);
uniform float strength = 0.0;        // steady brightness
uniform float reveal_origin_z = 0.0; // the X's appear from the rig forward ...
uniform float reveal_len = 0.0;      // ... up to this distance
uniform float flash_left = 0.0;      // edge bump: brightens the X's on that side
uniform float flash_right = 0.0;
uniform float time_s = 0.0;
uniform float bend_cx = 0.0;
uniform float bend_cy = 0.0;
uniform float bend_scale = 0.0;
uniform float cam_z = 0.0;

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
	float ahead = reveal_origin_z - world_pos.z;
	float shown = step(ahead, reveal_len);
	float flick = 0.8 + 0.2 * sin(time_s * 31.0 + world_pos.z * 2.3 + world_pos.x * 1.7);
	float flash = world_pos.x < 0.0 ? flash_left : flash_right;
	ALBEDO = lock_color;
	ALPHA = clamp((strength + flash) * shown * flick, 0.0, 1.0);
}
