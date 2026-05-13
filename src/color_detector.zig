const std = @import("std");
const clr = @import("color.zig");
const fnd = @import("found_color.zig");

pub const ColorDetector = struct {
    allocator: std.mem.Allocator,
    color: clr.Color,

    pub fn init(color: clr.Color, allocator: std.mem.Allocator) ColorDetector {
        return .{ .color = color, .allocator = allocator };
    }

    pub fn find_color(self: ColorDetector, text: []const u8) !std.ArrayList(fnd.FoundColor) {
        var colors = std.ArrayList(fnd.FoundColor).empty;

        const pound_rgb = try std.fmt.allocPrint(self.allocator, "#{s}", .{self.color.color_hex});
        defer self.allocator.free(pound_rgb);

        var offset: usize = 0;
        while (caselessIndexOf(text, pound_rgb, offset)) |start| {
            const after = start + pound_rgb.len;
            if (after < text.len and std.ascii.isHex(text[after])) {
                offset = start + 1;
                continue;
            }
            const abs_start: u32 = @intCast(start);
            try colors.append(self.allocator, .{
                .start = abs_start,
                .end = abs_start + 6,
                .color_type = .poundRGB,
            });
            offset = after;
        }

        return colors;
    }

    fn caselessIndexOf(haystack: []const u8, needle: []const u8, start: usize) ?usize {
        if (needle.len == 0 or start + needle.len > haystack.len) return null;
        var i = start;
        outer_loop: while (i <= haystack.len - needle.len) : (i += 1) {
            for (needle, 0..) |b, j| {
                if (std.ascii.toLower(haystack[i + j]) != std.ascii.toLower(b)) {
                    continue :outer_loop;
                }
            }
            return i;
        }
        return null;
    }
};
