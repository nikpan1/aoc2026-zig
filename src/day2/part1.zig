const std = @import("std");

const colors = "roygbv";

pub fn solve(input: []const u8) !?i64 {
    var distance: usize = 0;
    for (std.mem.trimEnd(u8, input, "\r\n")) |color| {
        const c = std.mem.findScalar(u8, colors, color) orelse return error.InvalidColor;
        const cycle = distance / colors.len;
        distance = if (distance % colors.len < c)
            cycle * colors.len + c
        else
            (cycle + 1) * colors.len + c;
    }
    return @intCast(distance);
}

test "day 2 part 1 examples" {
    try std.testing.expectEqual(16, (try solve("obbvb")).?);
    try std.testing.expectEqual(11, (try solve("roygbv")).?);
    try std.testing.expectEqual(30, (try solve("vbgyor")).?);
    try std.testing.expectEqual(35, (try solve("vvvvvv")).?);
}

test "day 2 part 1 starts at red and ignores trailing line endings" {
    try std.testing.expectEqual(6, (try solve("r\r\n")).?);
    try std.testing.expectError(error.InvalidColor, solve("x"));
}
