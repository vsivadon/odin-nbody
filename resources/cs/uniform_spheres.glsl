#version 460

layout(local_size_x = 8, local_size_y = 8, local_size_z = 8) in;

uniform int N;

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };
layout (binding = 1, std430) buffer vel_buffer { vec4 vel[]; };

#define M_PI 3.1415926535897932384626433832795

// A single iteration of Bob Jenkins' One-At-A-Time hashing algorithm.
uint hash( uint x ) {
    x += ( x << 10u );
    x ^= ( x >>  6u );
    x += ( x <<  3u );
    x ^= ( x >> 11u );
    x += ( x << 15u );
    return x;
}

// Compound versions of the hashing algorithm I whipped together.
uint hash( uvec2 v ) { return hash( v.x ^ hash(v.y)                         ); }
uint hash( uvec3 v ) { return hash( v.x ^ hash(v.y) ^ hash(v.z)             ); }
uint hash( uvec4 v ) { return hash( v.x ^ hash(v.y) ^ hash(v.z) ^ hash(v.w) ); }

// Construct a float with half-open range [0:1] using low 23 bits.
// All zeroes yields 0.0, all ones yields the next smallest representable value below 1.0.
float floatConstruct( uint m ) {
    const uint ieeeMantissa = 0x007FFFFFu; // binary32 mantissa bitmask
    const uint ieeeOne      = 0x3F800000u; // 1.0 in IEEE binary32

    m &= ieeeMantissa;                     // Keep only mantissa bits (fractional part)
    m |= ieeeOne;                          // Add fractional part to 1.0

    float  f = uintBitsToFloat( m );       // Range [1:2]
    return f - 1.0;                        // Range [0:1]
}

// Pseudo-random value in half-open range [0:1].
float random( float x ) { return floatConstruct(hash(floatBitsToUint(x))); }
float random( vec2  v ) { return floatConstruct(hash(floatBitsToUint(v))); }
float random( vec3  v ) { return floatConstruct(hash(floatBitsToUint(v))); }
float random( vec4  v ) { return floatConstruct(hash(floatBitsToUint(v))); }

vec3 pos_in_uniform_sphere(float radius, uvec3 id) {
  float u = random(id.x * 183460 + id.y * 4598 + id.z * 12905);
  float v = random(id.x * 2692 + id.y * 4019 + id.z * 888);
  float w = random(id.x * 7899 + id.y * 109846 + id.z * 42856);
  float theta = u * 2.0f * M_PI;
  float phi = acos(2.0f * v - 1.0f);
  float r = radius * pow(w, 1.0f/3.0f);
  vec3 p;
  p.x = r * sin(phi) * cos(theta);
  p.y = r * sin(phi) * sin(theta);
  p.z = r * cos(phi);
  return p;
}

uint idx(uvec3 id) {
  return id.x + id.y*N + id.z*N*N;
}

void main() {
  uvec3 id = gl_GlobalInvocationID;
  if (id.x >= N || id.y >= N || id.z >= N)
    return;
  uint i = idx(id);

  float radius = 1.0;

  float rand = random(id.x * 134608 + id.y * 5498 + id.z * 2915);
  bool right=false;
  if (rand<0.5f)
    right = true;

  vec3 p = pos_in_uniform_sphere(radius, id);

  float offx = 2.1;
  float offy = 0.7f;
  if (right)
    pos[i] = vec4(offx,offy,-10,0.0) + vec4(p, 0.0);
  else
    pos[i] = vec4(-offx,-offy,-10,0.0) + vec4(p, 0.0);


  float w = 1.5f;
  float v = 1.0f;
  if (right)
    vel[i] = vec4(-w, v, 0.0, 0.0);
  else
    vel[i] = vec4(w, -v, 0.0, 0.0);
}
