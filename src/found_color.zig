pub const ColorType = union(enum) {
    poundRGB,
    poundARGB,
};

pub const FoundColor = struct {
    color_type: ColorType,
    start: u32,
    end: u32,
};
