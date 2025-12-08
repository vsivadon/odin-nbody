package test

import "core:testing"

import gl "vendor:OpenGL"

import "../glhf"

@(test)
fail_shader_file_read :: proc(t: ^testing.T) {
	using glhf

	shader, ok := load_shader({"dummy"}, {.VERTEX_SHADER})
	testing.expect(t, !ok, "Shader load from dummy file did not return ok=false")
}

@(test)
fail_shader_compile :: proc(t: ^testing.T) {
	using glhf

	// Initialize OpenGL
	window := initialize(1, 1, "1")
	defer terminate(window)

	shader, ok := load_shader({"resources/test/vertex.glsl"}, {.VERTEX_SHADER})
	testing.expect(t, !ok, "Shader shouldn't have compiled")
}
