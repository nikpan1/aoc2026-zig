const std = @import("std");
pub const part1 = @import("part1.zig");
pub const part2 = @import("part2.zig");

pub const example = "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76";

const ByFrequency = struct {
    counts: []const usize,

    pub fn lessThan(self: ByFrequency, a: usize, b: usize) bool {
        return self.counts[a] > self.counts[b];
    }
};

pub fn product(input: []const u8, frequency: enum { most, least }) !i64 {
    const allocator = std.heap.page_allocator;
    var counts: std.AutoArrayHashMapUnmanaged(i64, usize) = .empty;
    defer counts.deinit(allocator);

    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |line| {
        const id = try std.fmt.parseInt(i64, line, 10);
        const entry = try counts.getOrPut(allocator, id);
        if (!entry.found_existing) entry.value_ptr.* = 0;
        entry.value_ptr.* += 1;
    }

    if (counts.count() < 3) return error.NotEnoughIds;
    counts.sort(ByFrequency{ .counts = counts.values() });

    const sorted = counts.keys();
    const ids = switch (frequency) {
        .most => sorted[0..3],
        .least => sorted[sorted.len - 3 ..],
    };
    return ids[0] * ids[1] * ids[2];
}
