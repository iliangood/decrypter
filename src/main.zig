const std = @import("std");

const Error = error{
    UnknownArgument,
    UndefinedArgument,
    ArgumentRedefinition,
    MissingValue,
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;
    const cwd = std.Io.Dir.cwd();

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    var stderr_writer = std.Io.File.stderr().writer(io, &.{});
    const stderr = &stderr_writer.interface;

    var input_file_path_opt: ?[]const u8 = null;
    var output_file_path_opt: ?[]const u8 = null;
    var alphabet_file_path_opt: ?[]const u8 = null;

    var args = init.minimal.args.iterate();
    _ = args.skip();
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "-h") or std.mem.eql(u8, arg, "--help")) {
            try stdout.print(
                \\-h/--help -- вывод этой подсказки
                \\-o/--output -- задать имя файла для записи\n
                \\-a/--alphabet -- задать алфавит
            , .{});
            return;
        } else if (std.mem.eql(u8, arg, "-o") or std.mem.eql(u8, arg, "--output")) {
            const arg_c = args.next() orelse {
                try stderr.print("Пропущено имя файла после -o/--output\n", .{});
                return Error.MissingValue;
            };
            if (output_file_path_opt == null) {
                output_file_path_opt = arg_c;
            } else {
                try stderr.print("Переопределение файла вывода\n", .{});
                return Error.ArgumentRedefinition;
            }
        } else if (std.mem.eql(u8, arg, "-a") or std.mem.eql(u8, arg, "--alphabet")) {
            const arg_c = args.next() orelse {
                try stderr.print("Пропущено имя файла после -a/--alphabet\n", .{});
                return Error.MissingValue;
            };
            if (alphabet_file_path_opt == null) {
                alphabet_file_path_opt = arg_c;
            } else {
                try stderr.print("Переопределение файла алфавита\n", .{});
                return Error.ArgumentRedefinition;
            }
        } else {
            if (input_file_path_opt == null) {
                input_file_path_opt = arg;
            } else {
                try stderr.print("Неизвестный аргумент:{s}\n", .{arg});
                return Error.UnknownArgument;
            }
        }
    }

    const input_file_path = input_file_path_opt orelse {
        try stderr.print("Не определено имя файла источника\n", .{});
        return Error.UndefinedArgument;
    };

    const alphabet_file_path = alphabet_file_path_opt orelse {
        try stderr.print("Не определено имя файла алфавита\n", .{});
        return Error.UndefinedArgument;
    };

    const output_file_path = output_file_path_opt orelse
        try std.mem.concat(allocator, u8, &.{ input_file_path, ".decrypted" });

    defer if (output_file_path_opt == null) {
        allocator.free(output_file_path);
    };

    const input_file = try cwd.openFile(io, input_file_path, .{ .mode = .read_only });
    defer input_file.close(io);
    var input_reader = input_file.reader(io, &.{});
    const input = try input_reader.interface.allocRemaining(allocator, .unlimited);
    defer allocator.free(input);

    const alphabet_file = try cwd.openFile(io, alphabet_file_path, .{ .mode = .read_only });
    defer alphabet_file.close(io);
    var alphabet_reader = alphabet_file.reader(io, &.{});
    const alphabet_str = try alphabet_reader.interface.allocRemaining(allocator, .unlimited);
    defer allocator.free(alphabet_str);
    // const alphabet = try Alphabet.parse(allocator, alphabet_str);
    // defer alphabet.deinit(allocator);

    const output_file = try cwd.createFile(io, output_file_path, .{});
    defer output_file.close(io);
}
