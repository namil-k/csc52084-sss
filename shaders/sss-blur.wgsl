// Separable SSS blur — based on Jimenez et al. 2015
// Kernel from SeparableSSS.h (Quality 0, 11 samples)

struct SSSParams {
  dir      : vec2f,
  sssWidth : f32,
  fovy     : f32,
}

@group(0) @binding(0) var colorTex : texture_2d<f32>;
@group(0) @binding(1) var depthTex : texture_2d<f32>;
@group(0) @binding(2) var samp     : sampler;
@group(0) @binding(3) var<uniform> params : SSSParams;

const N_SAMPLES = 11;
const kernel = array<vec4f, 11>(
  vec4f(0.560479, 0.669086, 0.784728, 0.0),
  vec4f(0.00471691, 0.000184771, 5.07566e-05, -2.0),
  vec4f(0.0192831, 0.00282018, 0.00084214, -1.28),
  vec4f(0.03639, 0.0130999, 0.00643685, -0.72),
  vec4f(0.0821904, 0.0358608, 0.0209261, -0.32),
  vec4f(0.0771802, 0.113491, 0.0793803, -0.08),
  vec4f(0.0771802, 0.113491, 0.0793803, 0.08),
  vec4f(0.0821904, 0.0358608, 0.0209261, 0.32),
  vec4f(0.03639, 0.0130999, 0.00643685, 0.72),
  vec4f(0.0192831, 0.00282018, 0.00084214, 1.28),
  vec4f(0.00471691, 0.000184771, 5.07565e-05, 2.0),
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
  let colorM = textureSampleLevel(colorTex, samp, in.uv, 0.0);

  let dims = textureDimensions(depthTex);
  let depthCoord = vec2i(in.uv * vec2f(dims));
  let depthM = textureLoad(depthTex, depthCoord, 0).r;

  if (depthM <= 0.0) {
    return colorM;
  }

  let distToProj = 1.0 / tan(0.5 * params.fovy);
  let scale = distToProj / depthM;

  var finalStep = params.sssWidth * scale * params.dir;
  finalStep *= 1.0 / 3.0;

  var blurred = colorM.rgb * kernel[0].rgb;

  for (var i = 1; i < N_SAMPLES; i++) {
    let offset = in.uv + kernel[i].a * finalStep;
    let c = textureSampleLevel(colorTex, samp, offset, 0.0).rgb;
    blurred += kernel[i].rgb * c;
  }

  return vec4f(blurred, colorM.a);
}
