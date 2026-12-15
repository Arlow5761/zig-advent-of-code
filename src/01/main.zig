const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var buffer: [64]u8 = undefined;
    var reader = Io.File.stdin().readerStreaming(io, &buffer);
    const stdin = &reader.interface;

    // me too lazy to use dict or smth
    var slots: [1024]u32 = @splat(0);

    while (try stdin.takeDelimiter('\n')) |line| {
        if (line.len == 0) break;
        const id = try std.fmt.parseUnsigned(u32, line, 10);
        slots[id] += 1;
    }

    var max1: u64 = 0;
    var max2: u64 = 0;
    var max3: u64 = 0;

    for (0..1024) |i| {
        // Inspired by bubble sort
        // Less optimal than 3 direct conditional branches

        if (slots[i] > slots[max3]) {
            max3 = i;
        }

        if (slots[max3] > slots[max2]) {
            std.mem.swap(u64, &max2, &max3);
        }

        if (slots[max2] > slots[max1]) {
            std.mem.swap(u64, &max1, &max2);
        }
    }

    const result = max1 * max2 * max3;

    var writer = Io.File.stdout().writerStreaming(io, &buffer);
    const stdout = &writer.interface;

    try stdout.print("{d}\n", .{result});
    try stdout.flush();
}
