// Copies the depth of the prepass into the first level of the pyramid, keeping the farthest sample of each pixel.
// SINGLE_SAMPLE reads a target without multisampling.

#ifdef SINGLE_SAMPLE
[[vk::binding(0, 0)]] Sampler2D<float> depth;
#else
[[vk::binding(0, 0)]] Sampler2DMS<float> depth;
#endif
[[vk::binding(1, 0)]] [[vk::image_format("r32f")]] RWTexture2D<float> outputDepth;

struct Push {
    int2 viewport;
    int samples;
    int unused;
};
[[vk::push_constant]] Push push;

[shader("compute")]
[numthreads(8, 8, 1)]
void computeMain(uint3 id : SV_DispatchThreadID) {
    int2 pixel = int2(id.xy);
    int2 size;
    outputDepth.GetDimensions(size.x, size.y);
    if (any(pixel >= size)) return;

    float farthest = 1.0;
    if (all(pixel < push.viewport)) {
#ifdef SINGLE_SAMPLE
        farthest = depth.Load(int3(pixel, 0));
#else
        farthest = 0.0;
        for (int index = 0; index < push.samples; ++index)
            farthest = max(farthest, depth.Load(pixel, index));
#endif
    }
    outputDepth[pixel] = farthest;
}
