const std = @import("std");
const stainer = @import("stainer");
const scan = @import("text_files_scanner.zig");
const arguments = @import("cli.zig");
const detector = @import("color_detector.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;
    const args = init.minimal.args;

    const cli = arguments.Cli.init(args, allocator, io);
    const command = try cli.parse_arguments();
    switch (command) {
        .replace => |c| try replace_call(c, allocator, io),
        .help => std.debug.print("Help!\n", .{}),
    }
}

fn replace_call(set: arguments.ReplaceSet, allocator: std.mem.Allocator, io: std.Io) !void {
    const scanner = scan.TextFilesScanner.init(set.directory, allocator, io);
    var files = try scanner.scan();
    defer {
        for (files.items) |item| allocator.free(item);
        files.deinit(allocator);
    }

    const color_detector = detector.ColorDetector.init(set.source_color, allocator);
    const sample = "        \"user\": \"#9370DAhr\", #9370da";

    var found_colors = try color_detector.find_color(sample);
    defer found_colors.deinit(allocator);

    for (found_colors.items) |color| {
        std.debug.print("Found colors: {d} {d}\n", .{ color.start, color.end });
    }

    for (files.items) |file| {
        std.debug.print("{s}\n", .{file});
    }
}
