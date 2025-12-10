package glhf

import "core:math"
import gl "vendor:OpenGL"

SSBO :: u32

/* Bind Shader Storage Buffer Object */
bind_ssbo :: proc(ssbo: SSBO) {
	gl.BindBuffer(gl.SHADER_STORAGE_BUFFER, ssbo)
}

/*
  Create SSBO from CPU data from static array.
  Destroy : defer destroy_ssbo
*/
create_ssbo_arr :: proc(data: ^[$N]$E) -> SSBO {
	ssbo: SSBO
	gl.GenBuffers(1, &ssbo)
	bind_ssbo(ssbo)
	gl.BufferStorage(gl.SHADER_STORAGE_BUFFER, size_of(E) * N, data, gl.MAP_READ_BIT)

	return ssbo
}


/*
  Create SSBO from CPU data from dynamic array.
  Destroy : defer destroy_ssbo
*/
create_ssbo_dyn :: proc(data: ^[dynamic]$E) -> SSBO {
	ssbo: SSBO
	gl.GenBuffers(1, &ssbo)
	bind_ssbo(ssbo)
	gl.BufferStorage(
		gl.SHADER_STORAGE_BUFFER,
		size_of(E) * len(data),
		rawptr(data),
		gl.MAP_READ_BIT,
	)

	return ssbo
}

/*
   Create SSBO from array length
   Destroy : defer destroy_ssbo
*/
create_ssbo_len :: proc(len: i32, $T: typeid) -> SSBO {
	ssbo: SSBO
	gl.GenBuffers(1, &ssbo)
	bind_ssbo(ssbo)
	gl.BufferStorage(gl.SHADER_STORAGE_BUFFER, size_of(T) * int(len), nil, gl.MAP_READ_BIT)
	return ssbo
}

create_ssbo :: proc {
	create_ssbo_arr,
	create_ssbo_dyn,
	create_ssbo_len,
}

init_ssbo_3D :: proc(ssbo: SSBO, cs_file: string, N: i32) {
	// Initialize with compute shader
	cs, ok := load_shader({cs_file}, {.COMPUTE_SHADER})
	defer destroy_shader(cs)

	// Bind SSBO - Shader
	bind_ssbo_to_shader(ssbo, cs, 0)
	shader_set(cs, "N", N)

	// Run
	n_wgroup := cast(u32)math.ceil(f32(N / 3.0 + 1) / 8.0)
	run_compute_shader(cs, {n_wgroup, n_wgroup, n_wgroup})
	wait_compute_shader()
}

/* Destroy Shader Storage Buffer Object */
destroy_ssbo :: proc(ssbo: ^SSBO) {
	gl.DeleteBuffers(1, ssbo)
}

/* Transfer Shader Storage Buffer Object GPU memory to CPU static array */
ssbo_to_cpu_arr :: proc(ssbo: SSBO, data: ^[$N]$E) {
	bind_ssbo(ssbo)
	gl.GetBufferSubData(gl.SHADER_STORAGE_BUFFER, 0, size_of(E) * N, data)
}

/* Transfer Shader Storage Buffer Object GPU memory to CPU static array */
ssbo_to_cpu_dyn :: proc(ssbo: SSBO, data: ^[dynamic]$E) {
	bind_ssbo(ssbo)
	gl.getBufferSubData(gl.SHADER_STORAGE_BUFFER, 0, size_of(E) * len(data), rawptr(data))
}

ssbo_to_cpu :: proc {
	ssbo_to_cpu_arr,
	ssbo_to_cpu_dyn,
}

/* Link SSBO to shader binding */
bind_ssbo_to_shader :: proc(ssbo: SSBO, shader: Shader, binding: u32) {
	bind_shader(shader)
	bind_ssbo(ssbo)
	gl.BindBufferBase(gl.SHADER_STORAGE_BUFFER, binding, ssbo)
}

/* Run compute shader */
run_compute_shader :: proc(shader: Shader, nwork_groups: [3]u32) {
	bind_shader(shader)
	gl.DispatchCompute(nwork_groups.x, nwork_groups.y, nwork_groups.z)
}

/* Wait for computation is finished */
wait_compute_shader :: proc() {
	gl.MemoryBarrier(gl.ALL_BARRIER_BITS)
}
