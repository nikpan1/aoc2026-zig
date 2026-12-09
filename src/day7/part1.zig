const std = @import("std");

pub const Point = struct {
    x: i64,
    y: i64,

    fn parse(text: []const u8) !Point {
        const x, const y = std.mem.cutScalar(u8, text, ',') orelse return error.InvalidPoint;
        return .{
            .x = try std.fmt.parseInt(i64, x, 10),
            .y = try std.fmt.parseInt(i64, y, 10),
        };
    }

    fn midpoint(a: i64, b: i64) !i64 {
        const sum = @as(i128, a) + b;
        if (@rem(sum, 2) != 0) return error.FractionalCoordinate;
        return @intCast(@divExact(sum, 2));
    }
};

const Location = union(enum) {
    instruction: []const u8,
    resolving,
    resolved: Point,
    ambiguous,
};

const Locations = std.StringHashMap(Location);

fn resolve(locations: *Locations, name: []const u8) !Point {
    const location = locations.getPtr(name) orelse return error.UnknownLocation;
    const instruction = switch (location.*) {
        .resolved => |point| return point,
        .resolving => return error.CyclicDependency,
        .ambiguous => return error.AmbiguousLocation,
        .instruction => |text| text,
    };

    location.* = .resolving;
    const point: Point = if (std.mem.cutPrefix(u8, instruction, "at ")) |coords|
        try Point.parse(coords)
    else if (std.mem.cutPrefix(u8, instruction, "between ")) |names| blk: {
        const first, const second = std.mem.cut(u8, names, " and ") orelse return error.InvalidInstruction;
        const a = try resolve(locations, first);
        const b = try resolve(locations, second);
        break :blk .{
            .x = try Point.midpoint(a.x, b.x),
            .y = try Point.midpoint(a.y, b.y),
        };
    } else blk: {
        const offset, const origin = std.mem.cut(u8, instruction, " from ") orelse return error.InvalidInstruction;
        const delta = try Point.parse(offset);
        const base = try resolve(locations, origin);
        break :blk .{
            .x = try std.math.add(i64, base.x, delta.x),
            .y = try std.math.add(i64, base.y, delta.y),
        };
    };

    location.* = .{ .resolved = point };
    return point;
}

pub fn solve(input: []const u8) !?Point {
    var locations = Locations.init(std.heap.page_allocator);
    defer locations.deinit();

    var lines = std.mem.tokenizeAny(u8, input, "\r\n");
    while (lines.next()) |line| {
        const name, const instruction = std.mem.cut(u8, line, " is ") orelse return error.InvalidInstruction;
        const entry = try locations.getOrPut(name);
        entry.value_ptr.* = if (entry.found_existing) .ambiguous else .{ .instruction = instruction };
    }
    return try resolve(&locations, "SHOVEL");
}

test "day 7 part 1 example ignores unrelated missing locations" {
    const input =
        \\A is at 10606,13707
        \\B is +17,-161 from A
        \\C is -91,+60 from D
        \\E is at 10379,13888
        \\G is +0,-0 from H
        \\SHOVEL is between F and C
        \\F is at 9960,13817
        \\D is between E and B
    ;
    try std.testing.expectEqual(Point{ .x = 10185, .y = 13797 }, (try solve(input)).?);
}

test "day 7 shared dependencies and negative coordinates" {
    const input = "SHOVEL is between A and B\r\nB is -4,+2 from A\r\nA is at -1,-9";
    try std.testing.expectEqual(Point{ .x = -3, .y = -8 }, (try solve(input)).?);
}

test "day 7 detects missing and cyclic dependencies" {
    try std.testing.expectError(error.UnknownLocation, solve("SHOVEL is +1,+1 from A"));
    try std.testing.expectError(error.CyclicDependency, solve("SHOVEL is +1,+1 from SHOVEL"));
}

test "day 7 part 1 input" {
    try std.testing.expectEqual(Point{ .x = 15512, .y = 14274 }, (try solve(@embedFile("input.txt"))).?);
}
