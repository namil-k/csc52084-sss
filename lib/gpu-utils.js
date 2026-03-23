// lib/gpu-utils.js — WebGPU buffer helpers

export function createGPUBuffer(device, data, usage) {
  const buffer = device.createBuffer({
    size: (data.byteLength + 3) & ~3,  // 4-byte aligned
    usage: usage | GPUBufferUsage.COPY_DST,
  });
  device.queue.writeBuffer(buffer, 0, data);
  return buffer;
}
