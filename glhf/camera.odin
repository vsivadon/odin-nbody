package glhf

import "core:math"
import "core:math/linalg"

Vec3 :: [3]f32

CameraMovement :: enum {
	FORWARD,
	BACKWARD,
	LEFT,
	RIGHT,
}

Camera :: struct {
	pos, front, up, right, worldup:       Vec3,
	yaw, pitch, speed, sensitivity, zoom: f32,
	projection:                           matrix[4, 4]f32,
}

/* Create a Camera with default settings. */
create_camera :: proc(width, height: i32) -> Camera {
	camera: Camera
	camera.pos = {0, 0, 0}
	camera.front = {0, 0, -1}
	camera.right = {1, 0, 0}
	camera.up = {0, 1, 0}
	camera.worldup = camera.up

	camera.yaw = -90
	camera.pitch = 0
	camera.speed = 10
	camera.sensitivity = 0.05
	camera.zoom = 45

	set_projection(&camera, width, height)

	return camera
}


update_camera_vectors :: proc(camera: ^Camera) {
	using math

	yaw_r := to_radians(camera.yaw)
	pitch_r := to_radians(camera.pitch)

	camera.front.x = cos(yaw_r) * cos(pitch_r)
	camera.front.y = sin(pitch_r)
	camera.front.z = sin(yaw_r) * cos(pitch_r)

	camera.front = linalg.normalize(camera.front)
	camera.right = linalg.normalize(linalg.cross(camera.front, camera.worldup))
	camera.up = linalg.normalize(linalg.cross(camera.right, camera.front))
}

get_view_matrix :: proc(camera: ^Camera) -> matrix[4, 4]f32 {
	return linalg.matrix4_look_at(camera.pos, camera.pos + camera.front, camera.up)
}

process_camera_keyboard_input :: proc(camera: ^Camera, dir: CameraMovement, dt: f32) {
	velocity := camera.speed * dt
	switch dir {
	case .FORWARD:
		camera.pos += camera.front * velocity
	case .BACKWARD:
		camera.pos -= camera.front * velocity
	case .LEFT:
		camera.pos -= camera.right * velocity
	case .RIGHT:
		camera.pos += camera.right * velocity
	}
}

process_camera_mouse_input :: proc(camera: ^Camera, xoffset, yoffset: f32) {
	xoffset := xoffset
	yoffset := yoffset

	xoffset *= camera.sensitivity
	yoffset *= camera.sensitivity

	camera.yaw += xoffset
	camera.pitch += yoffset

	// Make sure that when pitch is out of bounds, screen doesn't get flipped
	if camera.pitch > 89 {
		camera.pitch = 89
	}; if camera.pitch < -89 {
		camera.pitch = -89
	}

	update_camera_vectors(camera)
}

process_camera_scroll_input :: proc(camera: ^Camera, yoffset: f32) {
	camera.zoom -= yoffset
	if camera.zoom < 1 {
		camera.zoom = 1
	}; if camera.zoom > 45 {
		camera.zoom = 45
	}
}

set_projection :: proc(camera: ^Camera, width, height: i32) {
	using linalg

	camera.projection = matrix4_perspective(
		math.to_radians(camera.zoom),
		f32(width) / f32(height),
		0.1,
		100,
	)
}
