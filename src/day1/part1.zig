const std = @import("std");
const day = @import("mod.zig");

pub fn solve(input: []const u8) !?i64 {
    return try day.product(input, .most);
}

test "day 1 part 1 example" {
    try std.testing.expectEqual(186276, (try solve(day.example)).?);
}

test "day 1 part 1 input" {
    try std.testing.expectEqual(71020800, (try solve(@embedFile("input.txt"))).?);
}

test "day 1 requires three distinct IDs" {
    try std.testing.expectError(error.NotEnoughIds, solve("1\n2\n1"));
}
