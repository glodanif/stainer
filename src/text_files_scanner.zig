const std = @import("std");
const Allocator = std.mem.Allocator;

const text_file_extensions = [_][]const u8{
    ".txt",  ".md",   ".sh",   ".py",   ".xml",
    ".html", ".css",  ".json", ".conf", ".cfg",
    ".ini",  ".yaml", ".yml",  ".toml",
};
const TextFilesScanner = struct {
    directory: []const u8,
    allocator: Allocator,

    pub fn init(directory: []const u8, allocator: Allocator) TextFilesScanner {
        return .{ .directory = directory, .allocator = allocator };
    }

    pub fn scan(self: TextFilesScanner) ![][]const u8 {
        var dir = try std.fs.cwd().openDir(self.directory, .{ .iterate = true });
        defer dir.close();
    }
};
