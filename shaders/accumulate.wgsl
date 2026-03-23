// Weighted texture copy — used with additive blending to accumulate Gaussian results

struct AccumParams {
  weight : vec4f,  // rgb = per-channel weight for this Gaussian
}

@group(0) @binding(0) var tex  : texture_2d<f32>;
@group(0) @binding(1) var samp : sampler;
@group(0) @binding(2) var<uniform> params : AccumParams;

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
  let c = textureSampleLevel(tex, samp, in.uv, 0.0).rgb;
  return vec4f(c * params.weight.rgb, 1.0);
}
