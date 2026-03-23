struct BloomParams {
  threshold  : f32,
  intensity  : f32,
  pad0       : f32,
  pad1       : f32,
}

@group(0) @binding(0) var diffuseTex : texture_2d<f32>;
@group(0) @binding(1) var specTex    : texture_2d<f32>;
@group(0) @binding(2) var samp       : sampler;
@group(0) @binding(3) var<uniform> params : BloomParams;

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
  let diff = textureSampleLevel(diffuseTex, samp, in.uv, 0.0).rgb;
  let spec = textureSampleLevel(specTex, samp, in.uv, 0.0).rgb;
  let color = diff + spec;
  let bright = max(color - vec3f(params.threshold), vec3f(0.0));
  return vec4f(bright, 1.0);
}
