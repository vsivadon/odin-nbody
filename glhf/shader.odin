package glhf

import "core:fmt"
import "core:os"

import gl "vendor:OpenGL"

Program :: u32
Shader :: u32

/*
  Load shader program from shader files and their shader types.
  Call:
    files := \[2]string{"resources/vertex.glsl, "resources/frag.glsl"}
    types := \[2]gl.Shader_Type{.VERTEX_SHADER, .FRAGMENT_SHADER}
    shader, ok := load_shader(files, types)

  Destroy : defer destroy_shader(shader_program)
 */
load_shader :: proc(files: [$N]string, types: [N]gl.Shader_Type) -> (program: Program, ok: bool) {
	shaders: [N]Shader
	code: []byte

	for i in 0 ..< N {
		if code, ok = os.read_entire_file(files[i]); !ok {
			fmt.println("Couldn't load shader file : ", files[i])
			return
		}
		defer delete(code)
		if shaders[i], ok = gl.compile_shader_from_source(string(code), types[i]); !ok {
			fmt.println("Couldn't compile shader, from file :", files[i])
			return
		}
	}
	defer for shader in shaders {gl.DeleteShader(shader)}

	if program, ok = gl.create_and_link_program(shaders[:]); !ok {
		fmt.println("Couldn't create and link shader programs")
		return
	}

	ok = true
	return
}

/* Destructor of load_shader */
destroy_shader :: proc(program: Program) {
	gl.DeleteProgram(program)
}

/* Set i32 shader uniform */
shader_set_i32 :: proc(shader: Program, name: cstring, value: i32) {
	gl.Uniform1i(gl.GetUniformLocation(shader, name), value)
}
/* Set f32 shader uniform */
shader_set_f32 :: proc(shader: Program, name: cstring, value: f32) {
	gl.Uniform1f(gl.GetUniformLocation(shader, name), value)
}
/* Set mat4 shader uniform */
shader_set_mat4 :: proc(shader: Program, name: cstring, mat: ^matrix[4, 4]f32) {
	gl.UniformMatrix4fv(gl.GetUniformLocation(shader, name), 1, gl.FALSE, &mat[0, 0])
}
/* Set shader uniform */
shader_set :: proc {
	shader_set_i32,
	shader_set_f32,
	shader_set_mat4,
}

bind_shader :: proc(shader: Shader) {
	gl.UseProgram(shader)
}
