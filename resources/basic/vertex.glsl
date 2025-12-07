#version 460

in vec3 aPos;
in vec3 aColor;

out vec3 color;

uniform mat4 view;
uniform mat4 projection;

void main() {
  gl_Position = projection * view * vec4(aPos, 1.0f);
  // Just pass info to frag
  color = aColor;
}
