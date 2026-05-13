const std = @import("std");
const cl = @import("color_line.zig");
const detector = @import("color_detector.zig");

pub const FileReader = struct {
    file_path: []const u8,
    color_detector: detector.ColorDetector,
    allocator: std.mem.Allocator,
    io: std.Io,

    pub fn init(file_path: []const u8, color_detector: detector.ColorDetector, allocator: std.mem.Allocator, io: std.Io) FileReader {
        return .{ .file_path = file_path, .color_detector = color_detector, .allocator = allocator, .io = io };
    }

    pub fn scan_for_color_lines(self: FileReader) !std.ArrayList(cl.ColorLine) {
        var lines = std.ArrayList(cl.ColorLine).empty;

        const file = try std.Io.Dir.cwd().openFile(self.io, self.file_path, .{});
        defer file.close(self.io);

        var index: u32 = 0;
        var buffer: [4096]u8 = undefined;
        var reader = file.reader(self.io, &buffer);
        while (try reader.interface.takeDelimiter('\n')) |line| {
            index += 1;
            var line_result = try self.color_detector.find_color(line);
            if (line_result.items.len > 0) {
                try lines.append(self.allocator, .{
                    .file_path = self.file_path,
                    .line = try self.allocator.dupe(u8, line),
                    .line_number = index,
                    .found_colors = try line_result.toOwnedSlice(self.allocator),
                });
            } else {
                line_result.deinit(self.allocator);
            }
        }

        return lines;
    }
};
