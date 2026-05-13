pub const ColorType = union(enum) {
    poundRGB,
    poundARGB,
};

pub const FoundColor = struct {
    color_type: ColorType,
    start: u32,
    end: u32,

    pub fn init(start: u32, end: u32, color_type: ColorType) FoundColor {
        return .{ .start = start, .end = end, .color_type = color_type };
    }
};
