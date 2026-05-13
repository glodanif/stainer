const clr = @import("found_color.zig");

pub const ColorLine = struct {
    file_path: []const u8,
    line: []const u8,
    line_number: u32,
    found_colors: []const clr.FoundColor,
};
