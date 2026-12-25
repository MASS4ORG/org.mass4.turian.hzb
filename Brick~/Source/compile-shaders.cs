#:package Slangc.NET@2026.24.2
#:property GenerateDocumentationFile=true

// Compiles the Slang sources of the folder given into the SPIR-V beside them, with the compiler version the engine pins:
// dotnet run compile-shaders.cs -- <folder>
using Slangc.NET;

var folder = args[0];
Compile("base", "compute", "base.comp");
Compile("base", "compute", "base-single.comp", "-DSINGLE_SAMPLE");
Compile("reduce", "compute", "reduce.comp");
Compile("cull", "compute", "cull.comp");
Compile("depth", "vertex", "depth.vert");

void Compile(string source, string stage, string output, params string[] options) =>
    File.WriteAllBytes(Path.Combine(folder, output + ".spv"), SlangCompiler.Compile(
    [
        Path.Combine(folder, source + ".slang"), "-target", "spirv", "-profile", "spirv_1_5",
        "-entry", stage == "vertex" ? "vsMain" : "computeMain", "-stage", stage, .. options
    ]));
