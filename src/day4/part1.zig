const std = @import("std");

fn matches(barcode: []const u8, length: usize) bool {
    for (0..length) |column| {
        var color: u8 = '?';
        var i = column;
        while (i < barcode.len) : (i += length) {
            if (barcode[i] == '?') continue;
            if (color != '?' and color != barcode[i]) return false;
            color = barcode[i];
        }
    }
    return true;
}

fn minInstructions(barcode: []const u8) usize {
    for (1..barcode.len) |length| {
        if (matches(barcode, length)) return length;
    }
    return barcode.len;
}

pub fn solve(input: []const u8) !?i64 {
    var total: usize = 0;
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |barcode| {
        total += minInstructions(barcode);
    }
    return @intCast(total);
}

test "day 4 part 1 minimum instructions for each example" {
    const examples = [_][]const u8{ "rgbrgbrgbr", "?rv", "o??v???y", "??bg?v??", "??b?????", "???" };
    const expected = [_]usize{ 3, 2, 5, 4, 1, 1 };
    for (examples, expected) |barcode, count| {
        try std.testing.expectEqual(count, minInstructions(barcode));
    }
}

test "day 4 part 1 example total" {
    const input = "rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???";
    try std.testing.expectEqual(16, (try solve(input)).?);
}

test "day 4 part 1 conflicting colors separated by unknowns" {
    try std.testing.expectEqual(3, minInstructions("r?b"));
}
