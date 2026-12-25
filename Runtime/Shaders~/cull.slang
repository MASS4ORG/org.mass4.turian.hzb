// Tests the bounds of each draw against the depth pyramid and writes its indirect command, with no instance when hidden.

struct Candidate {
    float4 minimum;
    float4 maximum;
    uint4 command; // count, instances, start, vertex offset (indexed) or first instance (non-indexed)
    uint4 extra;   // x = first instance
};
[[vk::binding(0, 0)]] StructuredBuffer<Candidate> candidates;
[[vk::binding(1, 0)]] RWStructuredBuffer<uint> commands;
[[vk::binding(2, 0)]] Sampler2D<float> pyramid;
[[vk::binding(3, 0)]] RWStructuredBuffer<uint> counts; // 0 = visible, 1 = culled

struct Push {
    column_major float4x4 viewProjection;
    uint2 viewport;
    uint count;
    float bias;
};
[[vk::push_constant]] Push push;

bool hidden(Candidate candidate) {
    if (candidate.minimum.w == 0.0) return false;
    float2 low = 1.0;
    float2 high = -1.0;
    float nearest = 1.0;
    for (int corner = 0; corner < 8; ++corner) {
        float3 position = float3((corner & 1) == 0 ? candidate.minimum.x : candidate.maximum.x,
                                 (corner & 2) == 0 ? candidate.minimum.y : candidate.maximum.y,
                                 (corner & 4) == 0 ? candidate.minimum.z : candidate.maximum.z);
        float4 clip = mul(push.viewProjection, float4(position, 1.0));
        if (any(isnan(clip)) || any(isinf(clip)) || clip.w <= 0.0 || clip.z <= 0.0) return false;
        float3 ndc = clip.xyz / clip.w;
        low = min(low, ndc.xy);
        high = max(high, ndc.xy);
        nearest = min(nearest, ndc.z);
    }

    float2 pixels = float2(push.viewport);
    low = clamp(floor((low * 0.5 + 0.5) * pixels) - 1.0, 0.0, pixels - 1.0);
    high = clamp(ceil((high * 0.5 + 0.5) * pixels) + 1.0, 0.0, pixels - 1.0);
    float2 span = max(high - low + 1.0, 1.0);
    uint width, height, levels;
    pyramid.GetDimensions(0, width, height, levels);
    int level = min(int(ceil(log2(max(span.x, span.y)))), int(levels) - 1);
    int2 first = int2(low) >> level;
    int2 last = int2(high) >> level;
    float farthest = max(max(pyramid.Load(int3(first, level)), pyramid.Load(int3(last.x, first.y, level))),
                         max(pyramid.Load(int3(first.x, last.y, level)), pyramid.Load(int3(last, level))));
    // Relative to the distance left to the far plane: perspective depth crowds everything against it.
    return 1.0 - nearest < (1.0 - farthest) * (1.0 - push.bias);
}

[shader("compute")]
[numthreads(64, 1, 1)]
void computeMain(uint3 id : SV_DispatchThreadID) {
    uint index = id.x;
    if (index >= push.count) return;
    Candidate candidate = candidates[index];
    bool occluded = hidden(candidate);
    uint offset = index * 5;
    commands[offset] = candidate.command.x;
    commands[offset + 1] = occluded ? 0 : 1;
    commands[offset + 2] = candidate.command.z;
    commands[offset + 3] = candidate.command.w;
    commands[offset + 4] = candidate.extra.x;
    InterlockedAdd(counts[occluded ? 1 : 0], 1);
}
