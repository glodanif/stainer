const std = @import("std");
const stainer = @import("stainer");
const scan = @import("text_files_scanner.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;
    const scanner = scan.TextFilesScanner.init("/Users/glodanif/Documents/Development/Local/stainer", allocator, io);
    var files = try scanner.scan();
    defer {
        for (files.items) |item| allocator.free(item);
        files.deinit(allocator);
    }
    for (files.items) |file| {
        std.debug.print("{s}\n", .{file});
    }
}

test "simple test" {
    const gpa = std.testing.allocator;
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa);
    try list.append(gpa, 42);
    try std.testing.expectEqual(@as(i32, 42), list.pop());
}

test "fuzz example" {
    const Context = struct {
        fn testOne(context: @This(), input: []const u8) anyerror!void {
            _ = context;
            // Try passing `--fuzz` to `zig build test` and see if it manages to fail this test case!
            try std.testing.expect(!std.mem.eql(u8, "canyoufindme", input));
        }
    };
    try std.testing.fuzz(Context{}, Context.testOne, .{});
}
