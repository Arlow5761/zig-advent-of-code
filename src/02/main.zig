const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var buffer: [16]u8 = undefined;

    var reader = Io.File.stdin().readerStreaming(io, &buffer);
    const stdin = &reader.interface;

    var writer = Io.File.stdout().writerStreaming(io, &buffer);
    const stdout = &writer.interface;

    try stdout.writeAll("Optimize? [Y/n]: ");
    try stdout.flush();

    const optimize_input = try stdin.takeDelimiter('\n');
    const optimize = if (optimize_input) |i|
        std.mem.eql(u8, i, "Y") or std.mem.eql(u8, i, "y")
    else false;

    const period = 6; // r, o, y, g, b, v
    var distance: i32 = 0;

    if (optimize) {
        // We aggregate the number of each waypoint and order
        // them from r, o, y, g, b, v and calculate the distance
        // with a simpler algorithm that assumes the order

        var waypoint_counts: [period]i32 = @splat(0);

        while (true) {
            switch (try stdin.takeByte()) {
                'r'  => waypoint_counts[0] += 1,
                'o'  => waypoint_counts[1] += 1,
                'y'  => waypoint_counts[2] += 1,
                'g'  => waypoint_counts[3] += 1,
                'b'  => waypoint_counts[4] += 1,
                'v'  => waypoint_counts[5] += 1,
                else => break,
            }
        }

        var gap_size: i32 = 0;

        for (waypoint_counts) |count| {
            if (count > 0) {
                distance += 6 - gap_size;
                distance += (count - 1) * period;
                gap_size = 1;
            } else {
                gap_size += 1;
            }
        }
    } else {
        // We model the waypoints using modular arithmetic
        // which automatically wraps the waypoints around

        while (true) {
            const i: i32 = switch (try stdin.takeByte()) {
                'r'  => 0,
                'o'  => 1,
                'y'  => 2,
                'g'  => 3,
                'b'  => 4,
                'v'  => 5,
                else => break,
            };

            const j = @mod(distance, period);
            const d = @mod(i - j, period);

            // going to the same kind of waypoint should go to
            // the next one, not the current one
            if (d == 0) {
                distance += period;
            } else {
                distance += d;
            }
        }
    }

    try stdout.print("distance: {d}\n", .{distance});
    try stdout.flush();
}
