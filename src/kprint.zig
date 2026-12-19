const std = @import("std");
const uart = @import("uart.zig");

const Error = std.Io.Writer.Error;

var uart_writer = std.Io.Writer{
    .vtable = &vtable,
    .buffer = &.{},
};

const vtable = std.Io.Writer.VTable{
    .drain = drain,
};

fn drain(_: *std.Io.Writer, data: []const []const u8, splat: usize) Error!usize {
    var size: usize = 0;
    for (0..data.len - 1) |i| {
        uart.puts(data[i]);
        size += data[i].len;
    }
    for (0..splat) |_| uart.puts(data[data.len - 1]);
    size += data[data.len - 1].len * splat;

    return size;
}

pub fn kprint(comptime fmt: []const u8, args: anytype) void {
    uart_writer.print(fmt, args) catch {}; // error cannot be thrown here
}

pub fn writer() *std.Io.Writer {
    return &uart_writer;
}
