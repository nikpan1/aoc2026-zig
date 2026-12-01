const std = @import("std");
const days = @import("lib.zig").days;

fn parseIndex(arg: []const u8, max: usize) !usize {
    const n = try std.fmt.parseInt(usize, arg, 10);
    if (n == 0 or n > max) return error.OutOfRange;
    return n - 1;
}

fn inputPath(day: usize, buffer: []u8) ![]const u8 {
    return std.fmt.bufPrint(buffer, "src/day{d}/input.txt", .{day + 1});
}

fn solve(day: usize, part: usize, input: []const u8) !?i64 {
    inline for (days, 0..) |module, i| {
        if (day == i) {
            return switch (part) {
                0 => module.part1.solve(input),
                1 => module.part2.solve(input),
                else => error.OutOfRange,
            };
        }
    }
    return error.OutOfRange;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    if (args.len > 4) {
        std.debug.print("Usage: aoc [day [part [input_file]]]\n", .{});
        return error.InvalidArguments;
    }
    const day = if (args.len > 1) try parseIndex(args[1], days.len) else 0;
    const part = if (args.len > 2) try parseIndex(args[2], 2) else 0;
    var path_buffer: [64]u8 = undefined;
    const path = if (args.len > 3) args[3] else try inputPath(day, &path_buffer);
    const input = try std.Io.Dir.cwd().readFileAlloc(init.io, path, arena, .unlimited);
    const answer = try solve(day, part, input);

    var buffer: [4096]u8 = undefined;
    var stdout = std.Io.File.Writer.init(.stdout(), init.io, &buffer);
    const out = &stdout.interface;
    try out.print("Day {d}, part {d}: ", .{ day + 1, part + 1 });
    if (answer) |value| {
        try out.print("{d}\n", .{value});
    } else {
        try out.writeAll("not implemented\n");
    }
    try out.flush();
}

test "day and part numbers start at one" {
    try std.testing.expectEqual(0, try parseIndex("1", days.len));
    try std.testing.expectEqual(11, try parseIndex("12", days.len));
    try std.testing.expectEqual(1, try parseIndex("2", 2));
    try std.testing.expectError(error.OutOfRange, parseIndex("0", days.len));
    try std.testing.expectError(error.OutOfRange, parseIndex("13", days.len));
    try std.testing.expectError(error.OutOfRange, parseIndex("3", 2));
}

test "input paths use unpadded day numbers" {
    var buf: [64]u8 = undefined;
    try std.testing.expectEqualStrings("src/day1/input.txt", try inputPath(0, &buf));
    try std.testing.expectEqualStrings("src/day12/input.txt", try inputPath(11, &buf));
}

test "reject unknown modules and parts" {
    try std.testing.expectError(error.OutOfRange, solve(days.len, 0, ""));
    try std.testing.expectError(error.OutOfRange, solve(0, 2, ""));
}
