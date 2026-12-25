// Halves a level of the pyramid, keeping the farthest depth of each two by two pixels.

[[vk::binding(0, 0)]] Sampler2D<float> inputDepth;
[[vk::binding(1, 0)]] [[vk::image_format("r32f")]] RWTexture2D<float> outputDepth;

[shader("compute")]
[numthreads(8, 8, 1)]
void computeMain(uint3 id : SV_DispatchThreadID) {
    int2 pixel = int2(id.xy);
    int2 size;
    outputDepth.GetDimensions(size.x, size.y);
    if (any(pixel >= size)) return;

    int2 inputSize;
    inputDepth.GetDimensions(inputSize.x, inputSize.y);
    int2 source = pixel * 2;
    float farthest = 0.0;
    for (int y = 0; y < 2; ++y)
        for (int x = 0; x < 2; ++x)
            farthest = max(farthest, inputDepth.Load(int3(min(source + int2(x, y), inputSize - 1), 0)));
    outputDepth[pixel] = farthest;
}
