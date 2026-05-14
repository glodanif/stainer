const std = @import("std");
const clr = @import("color.zig");
const cln = @import("color_line.zig");

pub const ColorReplacer = struct {
    io: std.Io,
    allocator: std.mem.Allocator,
    target_color: clr.Color,

    pub fn init(target_color: clr.Color, allocator: std.mem.Allocator, io: std.Io) ColorReplacer {
        return .{ .target_color = target_color, .allocator = allocator, .io = io };
    }

    pub fn replace_color_in_line(self: ColorReplacer, line: cln.ColorLine) !void {
        std.debug.print("{s} => {s}\n", .{ line.line, self.target_color.color_hex });
    }
};
