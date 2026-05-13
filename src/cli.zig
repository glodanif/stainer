const std = @import("std");
const color = @import("color.zig");
const Iterator = std.process.Args.Iterator;

pub const ReplaceSet = struct {
    directory: []const u8,
    source_color: color.Color,
    target_color: color.Color,
};

pub const Command = union(enum) {
    replace: ReplaceSet,
    help,
};

pub const Cli = struct {
    allocator: std.mem.Allocator,
    args: std.process.Args,
    io: std.Io,

    pub fn init(args: std.process.Args, allocator: std.mem.Allocator, io: std.Io) Cli {
        return .{ .args = args, .allocator = allocator, .io = io };
    }

    pub fn parse_arguments(self: Cli) !Command {
        var iterator = Iterator.init(self.args);
        defer iterator.deinit();

        _ = iterator.next();

        const first = iterator.next() orelse return Command.help;
        if (std.mem.eql(u8, first, "replace")) {
            const set = try parse_replace_command(self, &iterator);
            return .{ .replace = set };
        }

        return Command.help;
    }

    fn parse_replace_command(self: Cli, iterator: *Iterator) !ReplaceSet {
        const directory_arg = iterator.next() orelse return error.MissingArgument;
        const directory = if (try does_directory_exist(self.io, directory_arg)) directory_arg else return error.MissingArgument;
        const source_color_arg = iterator.next() orelse return error.MissingArgumemnt;
        const source_color = try color.Color.init(source_color_arg);
        const target_color_arg = iterator.next() orelse return error.MissingArgument;
        const target_color = try color.Color.init(target_color_arg);
        return .{ .directory = directory, .source_color = source_color, .target_color = target_color };
    }

    fn does_directory_exist(io: std.Io, path: []const u8) !bool {
        if (std.Io.Dir.cwd().access(io, path, .{})) {
            return true;
        } else |err| {
            return switch (err) {
                error.FileNotFound => error.DirectoryNotExist,
                else => return error.AccessDenied,
            };
        }
    }
};
