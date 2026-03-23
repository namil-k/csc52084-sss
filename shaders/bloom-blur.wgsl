// Simple separable Gaussian blur for bloom (pixel-space, no depth)

struct BlurParams {
  dir    : vec2f,
  radius : f32,
  pad    : f32,
}

@group(0) @binding(0) var tex  : texture_2d<f32>;
@group(0) @binding(1) var samp : sampler;
@group(0) @binding(2) var<uniform> params : BlurParams;

const TAPS = 9;
const offsets = array<f32, 9>(-4.0, -3.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0, 4.0);
const weights = array<f32, 9>(
  0.0162, 0.0540, 0.1218, 0.1944, 0.2272, 0.1944, 0.1218, 0.0540, 0.0162
);

struct VertOut {
  @builtin(position) pos : vec4f,
  @location(0)       uv  : vec2f,
}

@vertex
fn vsMain(@builtin(vertex_index) vi : u32) -> VertOut {
  var pos = array<vec2f, 3>(
    vec2f(-1.0, -1.0),
    vec2f( 3.0, -1.0),
    vec2f(-1.0,  3.0),
  );
  var out : VertOut;
  out.pos = vec4f(pos[vi], 0.0, 1.0);
  out.uv = (pos[vi] + 1.0) * 0.5;
  out.uv.y = 1.0 - out.uv.y;
  return out;
}

@fragment
fn fsMain(in: VertOut) -> @location(0) vec4f {
  let texSize = vec2f(textureDimensions(tex));
  let step = params.dir * params.radius / texSize;

  var color = vec3f(0.0);
  for (var i = 0; i < TAPS; i++) {
    let uv = in.uv + offsets[i] * step;
    color += weights[i] * textureSampleLevel(tex, samp, uv, 0.0).rgb;
  }
  return vec4f(color, 1.0);
}
