// Driver minimale per la PL011 della macchina QEMU "virt".
// In QEMU la UART e' gia' pronta: basta scrivere nel data register.

const UART0_BASE: usize = 0x0900_0000;
const DR: *volatile u32 = @ptrFromInt(UART0_BASE + 0x00);
const FR: *volatile u32 = @ptrFromInt(UART0_BASE + 0x18);
const FR_TXFF: u32 = 1 << 5; // FIFO di trasmissione piena

pub fn putc(c: u8) void {
    if (c == '\n') putc('\r');
    while (FR.* & FR_TXFF != 0) {}
    DR.* = c;
}

pub fn puts(s: []const u8) void {
    for (s) |c| putc(c);
}

pub fn puthex(v: u64) void {
    puts("0x");
    var i: u7 = 64;
    while (i > 0) {
        i -= 4;
        putc("0123456789abcdef"[@as(usize, @truncate(v >> @intCast(i))) & 0xf]);
    }
}
