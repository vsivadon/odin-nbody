#version 460

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };
layout (binding = 1, std430) buffer vel_buffer { vec4 vel[]; };
layout (binding = 2, std430) buffer rho_buffer { float rho[]; };

out vec3 color;

uniform int N;

uniform mat4 view;
uniform mat4 projection;

void main() {
  uint i = gl_InstanceID;

  if (i >= N*N*N)
    return;

  gl_Position = projection * view * vec4(pos[i].xyz, 1.0f);

  vec3 blue = vec3(0.0f, 0.0f, 1.0f);
  vec3 rhoc = vec3(1.0f, 0.0f, 0.0f);
  color = mix(blue, rhoc, rho[i]/50000.0f);
}
