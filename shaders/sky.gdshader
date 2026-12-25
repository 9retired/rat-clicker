shader_type sky;

uniform sampler2D gradient1;

uniform vec3 special_sky_color = vec3(0.9,0.6,1.0);

void sky() {
	vec4 g = texture(gradient1, SKY_COORDS.yy + TIME * 0.3);
	if (AT_CUBEMAP_PASS) {
		COLOR = g.rgb;
	} else {
		COLOR = g.rgb;
	}
}
