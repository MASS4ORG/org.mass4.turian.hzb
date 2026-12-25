// Draws the occluders of the prepass; only their depth is kept.

struct Globals {
    column_major float4x4 projection;
    column_major float4x4 view;
};
[[vk::binding(0, 0)]] ConstantBuffer<Globals> globals;

struct Push {
    column_major float4x4 model;
};
[[vk::push_constant]] Push push;

[shader("vertex")]
float4 vsMain([[vk::location(0)]] float3 position : POSITION) : SV_Position {
    float4 world = mul(push.model, float4(position, 1.0));
    return mul(globals.projection, mul(globals.view, world));
}
