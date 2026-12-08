const std = @import("std");

const Light = struct {
    neighbors: [4]u32 = undefined,
    count: usize = 0,
    visited: bool = false,

    fn connect(self: *Light, id: u32) !void {
        for (self.neighbors[0..self.count]) |neighbor| {
            if (neighbor == id) return;
        }
        if (self.count == self.neighbors.len) return error.TooManyNeighbors;
        self.neighbors[self.count] = id;
        self.count += 1;
    }
};

pub fn solve(input: []const u8) !?i64 {
    const allocator = std.heap.page_allocator;
    var lights = std.AutoHashMap(u32, Light).init(allocator);
    defer lights.deinit();

    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |line| {
        const source, const targets = std.mem.cutScalar(u8, line, '-') orelse return error.InvalidLine;
        const a = try std.fmt.parseInt(u32, source, 10);
        var ids = std.mem.splitScalar(u8, targets, ',');
        while (ids.next()) |id| {
            const b = try std.fmt.parseInt(u32, id, 10);
            if (a == b) return error.InvalidWire;
            const first = try lights.getOrPutValue(a, .{});
            try first.value_ptr.connect(b);
            const second = try lights.getOrPutValue(b, .{});
            try second.value_ptr.connect(a);
        }
    }

    // Start from every boundary light and visit one layer at a time.
    var queue: std.ArrayList(u32) = .empty;
    defer queue.deinit(allocator);
    var it = lights.iterator();
    while (it.next()) |entry| {
        if (entry.value_ptr.count < 4) {
            entry.value_ptr.visited = true;
            try queue.append(allocator, entry.key_ptr.*);
        }
    }

    var start: usize = 0;
    while (start < queue.items.len) {
        const end = queue.items.len;
        if (end == lights.count() and end - start == 1) return queue.items[start];

        for (start..end) |i| {
            const light = lights.getPtr(queue.items[i]).?;
            for (light.neighbors[0..light.count]) |id| {
                const neighbor = lights.getPtr(id).?;
                if (neighbor.visited) continue;
                neighbor.visited = true;
                try queue.append(allocator, id);
            }
        }
        start = end;
    }
    return error.NoUniqueCenter;
}

test "day 6 part 1 example" {
    const input = "7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3";
    try std.testing.expectEqual(6, (try solve(input)).?);
}

test "day 6 wires are undirected and duplicates count once" {
    const input = "4-9,1\r\n2-9,5\r\n3-1,8\r\n7-8,5\r\n6-9,1,8,5\r\n9-6\r\n";
    try std.testing.expectEqual(6, (try solve(input)).?);
}

test "day 6 even grid has no unique center" {
    try std.testing.expectError(error.NoUniqueCenter, solve("1-2,3\n4-2,3"));
}

test "day 6 part 1 input" {
    try std.testing.expectEqual(513, (try solve(@embedFile("input.txt"))).?);
}
