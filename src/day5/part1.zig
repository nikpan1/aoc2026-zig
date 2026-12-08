const std = @import("std");

fn press(value: u64, button: []const u8) !u64 {
    var buf: [40]u8 = undefined;
    if (std.mem.eql(u8, button, "bksp")) return value / 10;
    if (std.mem.eql(u8, button, "oct")) {
        const octal = try std.fmt.bufPrint(&buf, "{o}", .{value});
        return std.fmt.parseInt(u64, octal, 10);
    }

    if (button[0] == '*') {
        return std.math.mul(u64, value, try std.fmt.parseInt(u64, button[1..], 10));
    }
    if (button[0] == '/') {
        const divisor = try std.fmt.parseInt(u64, button[1..], 10);
        if (divisor == 0) return error.DivisionByZero;
        return value / divisor;
    }

    if (std.mem.cut(u8, button, "->")) |pair| {
        const from, const to = pair;
        if (from.len == 0 or to.len == 0) return error.InvalidButton;
        const digits = try std.fmt.bufPrint(&buf, "{d}", .{value});
        const allocator = std.heap.page_allocator;
        const replaced = try std.mem.replaceOwned(u8, allocator, digits, from, to);
        defer allocator.free(replaced);
        return std.fmt.parseInt(u64, replaced, 10);
    }

    const appended = try std.fmt.bufPrint(&buf, "{d}{s}", .{ value, button });
    return std.fmt.parseInt(u64, appended, 10);
}

pub fn solve(input: []const u8) !?i64 {
    const allocator = std.heap.page_allocator;
    var buttons: std.ArrayList([]const u8) = .empty;
    defer buttons.deinit(allocator);

    var tokens = std.mem.tokenizeAny(u8, input, "[] \t\r\n");
    while (tokens.next()) |button| try buttons.append(allocator, button);

    var results = std.AutoHashMap(u64, void).init(allocator);
    defer results.deinit();
    try results.put(0, {});

    for (buttons.items) |first| {
        const a = try press(0, first);
        try results.put(a, {});
        for (buttons.items) |second| {
            const b = try press(a, second);
            try results.put(b, {});
            for (buttons.items) |third| {
                try results.put(try press(b, third), {});
            }
        }
    }

    var total: u64 = 0;
    var values = results.keyIterator();
    while (values.next()) |value| total = try std.math.add(u64, total, value.*);
    return std.math.cast(i64, total) orelse error.Overflow;
}

test "day 5 part 1 example" {
    const input = "[9] [*9] [/2] [1->9] [oct] [bksp]";
    try std.testing.expectEqual(4268, (try solve(input)).?);
}

test "day 5 replaces all occurrences including the initial zero" {
    try std.testing.expectEqual(808, try press(101, "1->8"));
    try std.testing.expectEqual(8, (try solve("[0->8]")).?);
}

test "day 5 counts each reachable number once across all three presses" {
    try std.testing.expectEqual(123, (try solve("[1] [1]")).?);
    try std.testing.expectEqual(255, try press(try press(123, "oct"), "oct"));
    try std.testing.expectEqual(0, try press(5, "bksp"));
    try std.testing.expectEqual(16, try press(118, "/7"));
}
