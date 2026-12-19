const std = @import("std");
const kprint = @import("kprint.zig").kprint;

comptime {
    _ = @import("boot.zig");
}

fn currentEl() u2 {
    const el = asm volatile ("mrs %[el], CurrentEL"
        : [el] "=r" (-> u64),
    );
    return @truncate(el >> 2);
}

export fn kernel_main() void {
    kprint("Hello, world!\n", .{});
    kprint("EL{d}\n", .{currentEl()});
}

// Senza OS Zig ha bisogno di un panic handler: stampa sulla UART e ferma il core.
pub const panic = std.debug.FullPanic(kernelPanic);

fn kernelPanic(msg: []const u8, _: ?usize) noreturn {
    kprint("\nPANIC: {s}\n", .{msg});
    while (true) asm volatile ("wfe");
}
