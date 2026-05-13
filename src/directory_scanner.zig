const std = @import("std");
const Allocator = std.mem.Allocator;

const text_file_extensions = [_][]const u8{
    ".txt",  ".md",   ".sh",   ".py",   ".xml",
    ".html", ".css",  ".json", ".conf", ".cfg",
    ".ini",  ".yaml", ".yml",  ".toml", ".jsonc",
    ".lua",
};

const ignored_directories_paths = [_][]const u8{
    ".git/",
};

pub const DirectoryScanner = struct {
    directory: []const u8,
    allocator: Allocator,
    io: std.Io,

    pub fn init(directory: []const u8, allocator: Allocator, io: std.Io) DirectoryScanner {
        return .{ .directory = directory, .allocator = allocator, .io = io };
    }

    pub fn scan(self: DirectoryScanner) !std.ArrayList([]const u8) {
        var text_files = std.ArrayList([]const u8).empty;

        var dir = try std.Io.Dir.cwd().openDir(self.io, self.directory, .{ .iterate = true });
        defer dir.close(self.io);

        var walker = try dir.walk(self.allocator);
        defer walker.deinit();

        while (try walker.next(self.io)) |entry| {
            if (entry.kind == .file) {
                if (isInIgnoredDirectory(entry.path, &ignored_directories_paths)) {
                    continue;
                }
                if (!hasExtension(entry.basename, &text_file_extensions)) {
                    continue;
                }
                const full_path = try std.fs.path.join(self.allocator, &.{ self.directory, entry.path });
                try text_files.append(self.allocator, full_path);
            }
        }

        return text_files;
    }

    fn hasExtension(name: []const u8, extensions: []const []const u8) bool {
        for (extensions) |ext| {
            if (std.mem.endsWith(u8, name, ext)) return true;
        }
        return false;
    }

    fn isInIgnoredDirectory(path: []const u8, ignored_directories: []const []const u8) bool {
        for (ignored_directories) |directory| {
            if (std.mem.startsWith(u8, path, directory)) return true;
        }
        return false;
    }
};
