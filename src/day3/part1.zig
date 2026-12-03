const std = @import("std");

pub fn solve(input: []const u8) !?i64 {
    const allocator = std.heap.page_allocator;
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(allocator);

    var lines = std.mem.splitScalar(u8, std.mem.trimEnd(u8, input, "\r\n"), '\n');
    while (lines.next()) |line| {
        const row = std.mem.trimEnd(u8, line, "\r");
        if (rows.items.len > 0 and row.len != rows.items[0].len) return error.UnevenRows;
        try rows.append(allocator, row);
    }

    var squares: i64 = 0;
    for (rows.items, 0..) |top, y| {
        for (top, 0..) |cell, x| {
            if (cell != '#') continue;

            const limit = @min(top.len - x, rows.items.len - y);
            for (1..limit) |d| {
                const bottom = rows.items[y + d];
                if (top[x + d] == '#' and bottom[x] == '#' and bottom[x + d] == '#') {
                    squares += 1;
                }
            }
        }
    }
    return squares;
}

test "day 3 part 1 examples" {
    const examples = [_][]const u8{
        "#...#\n.....\n.....\n.....\n#...#",
        ".#..#\n.....\n.....\n.#..#\n.....",
        ".....\n.....\n.##..\n.##..\n.....",
        "#.###\n.##.#\n##.##\n.#.#.\n.##.#",
        "#..#\n.##.\n.##.\n#..#",
        "#...#\n.....\n..#.#\n.....\n#.#.#",
        "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#",
        ".##..\n.##.#\n.....\n#.##.\n..##.",
        "#.#.#\n.....\n#.#.#\n.....\n#.#.#",
        "#####\n#####\n#####\n#####\n#####",
    };
    const expected = [_]i64{ 1, 1, 1, 1, 2, 2, 2, 2, 5, 30 };
    for (examples, expected) |map, count| {
        try std.testing.expectEqual(count, (try solve(map)).?);
    }
}

test "day 3 part 1 map boundaries" {
    try std.testing.expectEqual(0, (try solve("#")).?);
    try std.testing.expectEqual(2, (try solve("###\r\n###\r\n")).?);
    try std.testing.expectError(error.UnevenRows, solve("##\n#"));
}
