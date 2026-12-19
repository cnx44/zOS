const std = @import("std");

pub fn build(b: *std.Build) void {
    // AArch64 bare metal, stessa CPU emulata da QEMU.
    const target = b.resolveTargetQuery(.{
        .cpu_arch = .aarch64,
        .os_tag = .freestanding,
        .abi = .none,
        .cpu_model = .{ .explicit = &std.Target.aarch64.cpu.cortex_a72 },
        // MMU spenta = tutta la memoria e' Device: niente accessi non allineati
        .cpu_features_add = std.Target.aarch64.featureSet(&.{.strict_align}),
    });
    const optimize = b.standardOptimizeOption(.{});

    const kernel = b.addExecutable(.{
        .name = "kernel.elf",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .code_model = .small,
        }),
    });
    kernel.setLinkerScript(b.path("linker.ld"));
    kernel.entry = .{ .symbol_name = "_start" };
    b.installArtifact(kernel);

    // Immagine raw, come l'objcopy del Makefile
    const bin = b.addObjCopy(kernel.getEmittedBin(), .{ .format = .binary });
    b.getInstallStep().dependOn(&b.addInstallBinFile(bin.getOutput(), "kernel.bin").step);

    // Escape di QEMU su Ctrl-] (0x1d): Ctrl-A e' il prefix di tmux
    const qemu_args = [_][]const u8{
        "qemu-system-aarch64", "-M",         "virt",
        "-cpu",                "cortex-a72", "-m",
        "128M",                "-nographic", "-echr",
        "0x1d",                "-kernel",
    };

    // zig build run  -> esci con Ctrl-] poi X
    const run = b.addSystemCommand(&qemu_args);
    run.addArtifactArg(kernel);
    b.step("run", "Avvia il kernel in QEMU").dependOn(&run.step);

    // zig build debug -> QEMU fermo su :1234
    //   lldb zig-out/bin/kernel.elf -o "gdb-remote 1234"
    const debug = b.addSystemCommand(&qemu_args);
    debug.addArtifactArg(kernel);
    debug.addArgs(&.{ "-s", "-S" });
    b.step("debug", "Avvia QEMU in attesa del debugger").dependOn(&debug.step);

    // zig build dump -> disassembly (serve llvm-objdump nel PATH)
    const dump = b.addSystemCommand(&.{ "llvm-objdump", "-d" });
    dump.addArtifactArg(kernel);
    b.step("dump", "Disassembla il kernel").dependOn(&dump.step);
}
