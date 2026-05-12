const std = @import("std");

const ColorValidationError = error{ IncorrectLength, NoLeadingPound, NonHexValue };

pub const Color = struct {
    color_hex: []const u8,

    pub fn init(color_str: []const u8) !Color {
        if (color_str.len != 7) {
            return ColorValidationError.IncorrectLength;
        } else if (color_str[0] != '#') {
            return ColorValidationError.NoLeadingPound;
        } else if (!isHexString(color_str[1..])) {
            return ColorValidationError.NonHexValue;
        } else {
            return .{ .color_hex = color_str };
        }
    }

    fn isHexString(s: []const u8) bool {
        for (s) |c| {
            switch (c) {
                '0'...'9', 'a'...'f', 'A'...'F' => {},
                else => return false,
            }
        }
        return true;
    }
};
