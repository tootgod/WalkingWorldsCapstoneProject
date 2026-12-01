shader_type spatial;

uniform sampler2D palette : source_color, filter_nearest;
uniform bool head;
uniform bool use_baked_mask = false; 
uniform vec4 pants : source_color = vec4(0.0);
uniform vec4 shirt : source_color = vec4(0.0);
uniform vec4 hair : source_color = vec4(0.0);
varying vec3 model_position;
varying vec4 baked; 

void vertex() {
	model_position = VERTEX;
}

void fragment() {
	vec3 original = texture(palette, UV).rgb;
	vec4 dye = vec4(0.0);

	if (abs(UV.x - 0.09375) < 0.01) {
		if (!head) {
			dye = pants;
		} else if (!(abs(model_position.z - 0.16) < 0.001 && abs(model_position.x) < 0.105 && model_position.y < 0.505)) {
			dye = hair;
		}
	} else if (!head && abs(UV.x - 0.59375) < 0.01 && model_position.y > 0.15) {
		dye = shirt;
	}
	ALBEDO = mix(original, dye.rgb, dye.a);
	ROUGHNESS = 1.0;
}
