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

    var min1: u64 = 0;
    var min2: u64 = 0;
    var min3: u64 = 0;

    for (0..1024) |i| {
        // Inspired by bubble sort
        // Less optimal than 3 direct conditional branches

        // Filter out ids that were not found
        if (slots[i] == 0) continue;

        // Initialization (Find first non-empty id)

        if (max1 == 0 and i != 0) {
            max1 = i;
        }

        if (max2 == 0 and i != 0) {
            max2 = i;
        }

        if (max3 == 0 and i != 0) {
            max3 = i;
        }

        if (min1 == 0 and i != 0) {
            min1 = i;
        }

        if (min2 == 0 and i != 0) {
            min2 = i;
        }

        if (min3 == 0 and i != 0) {
            min3 = i;
        }

        // Max aggregation

        if (slots[i] > slots[max3]) {
            max3 = i;
        }

        if (slots[max3] > slots[max2]) {
            std.mem.swap(u64, &max2, &max3);
        }

        if (slots[max2] > slots[max1]) {
            std.mem.swap(u64, &max1, &max2);
        }

        // Min aggregation

        if (slots[i] < slots[min3]) {
            min3 = i;
        }

        if (slots[min3] < slots[min2]) {
            std.mem.swap(u64, &min2, &min3);
        }

        if (slots[min2] < slots[min1]) {
            std.mem.swap(u64, &min1, &min2);
        }
    }

    const max = max1 * max2 * max3;
    const min = min1 * min2 * min3;

    var writer = Io.File.stdout().writerStreaming(io, &buffer);
    const stdout = &writer.interface;

    try stdout.print("max: {d}\nmin: {d}\n", .{ max, min });
    try stdout.flush();
}
