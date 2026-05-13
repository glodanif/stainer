const std = @import("std");
const clr = @import("color.zig");
const fnd = @import("found_color.zig");

const ColorDetector = struct {
    allocator: std.mem.Allocator,
    color: clr.Color,

    pub fn init(color: clr.Color, allocator: std.mem.Allocator) ColorDetector {
        return .{ .color = color, .allocator = allocator };
    }

    pub fn find_color(self: ColorDetector, text: []const u8) std.ArrayList(fnd.FoundColor) {
        var colors = std.ArrayList(fnd.FoundColor).empty;

        const pound_rgb = std.fmt.allocPrint(self.allocator, "#{s}", .{self.color.color_hex}) orelse "";
        defer self.allocator.free(pound_rgb);

        if (std.mem.indexOf(u8, text, pound_rgb) != null) {
            const found_color = fnd.FoundColor.init(0, 1, fnd.ColorType.poundRGB);
            try colors.append(self.allocator, found_color);
        }

        return colors;
    }
};
