const std = @import("std");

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
        var iterator = std.process.Args.Iterator.init(self.args);
        defer iterator.deinit();

        _ = iterator.next();

        const first = iterator.next() orelse return Command.help;
        if (std.mem.eql(u8, first, "replace")) {
            const second = iterator.next() orelse return error.MissingArgument;
            return .{ .replace = .{ .directory = second } };
        }

        return Command.help;
    }
};
