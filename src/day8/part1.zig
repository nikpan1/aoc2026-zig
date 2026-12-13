const std = @import("std");

fn field(line: ?[]const u8, prefix: []const u8) ![]const u8 {
    const text = line orelse return error.MissingField;
    return std.mem.cutPrefix(u8, text, prefix) orelse error.InvalidField;
}

/// The caller owns the returned password and frees it with page_allocator.
pub fn solve(input: []const u8) !?[]u8 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    const seed = try field(lines.next(), "Seed: ");
    const start = try std.fmt.parseInt(usize, try field(lines.next(), "Password start: "), 10);
    const length = try std.fmt.parseInt(usize, try field(lines.next(), "Password length: "), 10);
    if (start == 0) return error.InvalidStart;

    const allocator = std.heap.page_allocator;
    const end = try std.math.add(usize, start - 1, length);
    const text = try allocator.alloc(u8, end);
    defer allocator.free(text);

    var used = @min(seed.len, end);
    @memcpy(text[0..used], seed[0..used]);
    var step: usize = 1;
    while (used < end) : (step += 1) {
        const first = step - 1;
        if (first + step > used) return error.SeedTooShort;
        const source = text[first..][0..step];
        // The last step may end partway through the reversed block.
        const count = @min(step, end - used);
        for (0..count) |i| {
            text[used + i] = source[step - 1 - i];
        }
        used += count;
    }

    return try allocator.dupe(u8, text[start - 1 .. end]);
}

fn expectPassword(input: []const u8, expected: []const u8) !void {
    const password = (try solve(input)).?;
    defer std.heap.page_allocator.free(password);
    try std.testing.expectEqualStrings(expected, password);
}

test "day 8 part 1 example" {
    try expectPassword("Seed: abcde\nPassword start: 60\nPassword length: 8", "dceacbed");
}

test "day 8 reads from the seed and across step boundaries" {
    try expectPassword("Seed: abcde\r\nPassword start: 1\r\nPassword length: 3\r\n", "abc");
    try expectPassword("Seed: abcde\nPassword start: 5\nPassword length: 3", "eac");
}

test "day 8 positions start at one" {
    try std.testing.expectError(error.InvalidStart, solve("Seed: abcde\nPassword start: 0\nPassword length: 2"));
}
