const std = @import("std");
const uart = @import("uart.zig");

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
    uart.puts("Hello, world!\n");
    uart.puts("EL");
    uart.putc('0' + @as(u8, currentEl()));
    uart.putc('\n');
}

// Senza OS Zig ha bisogno di un panic handler: stampa sulla UART e ferma il core.
pub const panic = std.debug.FullPanic(kernelPanic);

fn kernelPanic(msg: []const u8, _: ?usize) noreturn {
    uart.puts("\nPANIC: ");
    uart.puts(msg);
    uart.putc('\n');
    while (true) asm volatile ("wfe");
}
