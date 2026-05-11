const std = @import("std");
const Iterator = std.process.Args.Iterator;

pub const Command = union(enum) {
    replace: struct {
        directory: []const u8,
    },
    help,
};

pub const Cli = struct {
    allocator: std.mem.Allocator,
    args: std.process.Args,

    pub fn init(args: std.process.Args, allocator: std.mem.Allocator) Cli {
        return .{ .args = args, .allocator = allocator };
    }

    pub fn parse_arguments(self: Cli) !Command {
        var iterator = Iterator.init(self.args);
        defer iterator.deinit();

        _ = iterator.next();

        const first = iterator.next() orelse return Command.help;
        if (std.mem.eql(u8, first, "replace")) {
            return try parse_replace_command(&iterator);
        }

        return Command.help;
    }

    fn parse_replace_command(iterator: *Iterator) !Command {
        const second = iterator.next() orelse return error.MissingArgument;
        return .{ .replace = .{ .directory = second } };
    }
};
