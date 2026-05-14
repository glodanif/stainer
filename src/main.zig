const std = @import("std");
const stainer = @import("stainer");
const scan = @import("directory_scanner.zig");
const arguments = @import("cli.zig");
const detector = @import("color_detector.zig");
const replacer = @import("color_replacer.zig");
const fr = @import("file_reader.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;
    const args = init.minimal.args;

    const cli = arguments.Cli{ .args = args, .allocator = allocator, .io = io };
    const command = try cli.parse_arguments();
    switch (command) {
        .replace => |c| try replace_call(c, allocator, io),
        .help => std.debug.print("Help!\n", .{}),
    }
}

fn replace_call(set: arguments.ReplaceSet, allocator: std.mem.Allocator, io: std.Io) !void {
    const scanner = scan.DirectoryScanner{ .directory = set.directory, .allocator = allocator, .io = io };
    var files = try scanner.scan();
    defer {
        for (files.items) |item| allocator.free(item);
        files.deinit(allocator);
    }

    const color_detector = detector.ColorDetector{ .color = set.source_color, .allocator = allocator };
    const color_replacer = replacer.ColorReplacer{ .target_color = set.target_color, .allocator = allocator, .io = io };

    for (files.items) |file| {
        const file_reader = fr.FileReader{ .file_path = file, .color_detector = color_detector, .allocator = allocator, .io = io };
        var lines = try file_reader.scan_for_color_lines();
        defer {
            for (lines.items) |line| {
                allocator.free(line.line);
                allocator.free(line.found_colors);
            }
            lines.deinit(allocator);
        }

        std.debug.print("{s}\n", .{file});
        for (lines.items) |line| {
            try color_replacer.replace_color_in_line(line);
            std.debug.print("{d}: {s}\n", .{ line.line_number, line.line });
        }
    }
}
