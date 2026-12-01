const std = @import("std");
const day = @import("mod.zig");

pub fn solve(input: []const u8) !?i64 {
    return try day.product(input, .least);
}

test "day 1 part 2 example" {
    try std.testing.expectEqual(193050, (try solve(day.example)).?);
}
