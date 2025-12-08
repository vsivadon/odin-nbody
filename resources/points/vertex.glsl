#version 460

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };

uniform int N;

uniform mat4 view;
uniform mat4 projection;

void main() {
  uint i = gl_InstanceID;

  if (i >= N*N*N)
    return;

  gl_Position = projection * view * vec4(pos[i].xyz, 1.0f);
}
