#version 460

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };
layout (binding = 1, std430) buffer vel_buffer { vec4 vel[]; };

out vec3 color;

uniform int N;

uniform mat4 view;
uniform mat4 projection;

void main() {
  uint i = gl_InstanceID;

  if (i >= N*N*N)
    return;

  gl_Position = projection * view * vec4(pos[i].xyz, 1.0f);

  color = vec3(1.0f);
}
