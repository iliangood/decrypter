const std = @import("std");

const Error = error{
    UnknownArgument,
    UndefinedArgument,
    ArgumentRedefinition,
    MissingValue,
};

// const _Alphabet = struct {
//     pub const Letter = struct {
//         letter: []const u8,
//         frequency: f64,
//         pub fn clone(self: *const @This(), allocator: std.mem.Allocator) std.mem.Allocator.Error!@This() {
//             return .{ .letter = try allocator.dupe(u8, self.letter), .frequency = self.frequency };
//         }
//         pub fn deinit(self: *@This(), allocator: std.mem.Allocator) void {
//             allocator.free(self.letter);
//         }
//         pub fn lesserThen(_: void, lhs: @This(), rhs: @This()) bool {
//             return std.mem.order(u8, lhs.letter, rhs.letter) == .lt;
//         }
//     };
//     const Json = struct {
//         letters: []Letter,
//         pub fn parse(allocator: std.mem.Allocator, slice: []const u8) std.json.ParseError(std.json.Scanner)!@This() {
//             const parsed = try std.json.parseFromSlice(@This(), allocator, slice, .{});
//             defer parsed.deinit();
//             var self = @This(){ .letters = try allocator.alloc(Letter, parsed.value.letters.len) };
//             errdefer allocator.free(self.letters);
//             for (0..parsed.value.letters.len) |i| {
//                 self.letters[i] = parsed.value.letters[i].clone(allocator) catch |err| {
//                     for (0..i) |j| {
//                         self.letters[j].deinit(allocator);
//                     }
//                     return err;
//                 };
//             }
//             return self;
//         }
//     };
//
//     letters: [][]const u8,
//     letters_frequency: []f64,
//
//     fn from_json(allocator: std.mem.Allocator, json: *Json) std.mem.Allocator.Error!@This() {
//         var self = @This(){
//             .letters = try allocator.alloc([]const u8, json.letters.len),
//             .letters_frequency = try allocator.alloc(f64, json.letters.len),
//         };
//         errdefer allocator.free(self.letters);
//         errdefer allocator.free(self.letters_frequency);
//         std.mem.sort(Letter, json.letters, {}, Letter.lesserThen);
//         for (json.letters, 0..json.letters.len) |letter, i| {
//             self.letters[i] = letter.letter;
//             self.letters_frequency[i] = letter.frequency;
//         }
//         return self;
//     }
//
//     pub fn parse(allocator: std.mem.Allocator, slice: []const u8) std.json.ParseError(std.json.Scanner)!@This() {
//         var json = try Json.parse(allocator, slice);
//         const self = try from_json(allocator, &json);
//         allocator.free(json.letters);
//         return self;
//     }
// };

const Alphabet = struct {
    const Letter = struct {
        letter: []const u8,
        frequency: f64,
        pub fn lessThan(_: void, lhs: @This(), rhs: @This()) bool {
            return std.mem.order(u8, lhs.letter, rhs.letter) == .lt;
        }
    };
    const JsonFormat = struct {
        letters: []Letter,
    };

    letters: [][]const u8,
    frequency: []f64,

    pub fn parse(allocator: std.mem.Allocator, slice: []const u8) (std.mem.Allocator.Error || std.json.ParseError(std.json.Scanner))!@This() {
        const parsed = try std.json.parseFromSlice(JsonFormat, allocator, slice, .{});
        defer parsed.deinit();
        const json = parsed.value;
        std.sort.pdq(Letter, json.letters, {}, Letter.lessThan);
        const letters = try allocator.alloc([]const u8, json.letters.len);
        errdefer allocator.free(letters);
        const frequency = try allocator.alloc(f64, json.letters.len);
        errdefer allocator.free(frequency);
        for (json.letters, 0..) |letter, i| {
            frequency[i] = letter.frequency;
            letters[i] = allocator.dupe(u8, letter.letter) catch |err| {
                for (letters[0..i]) |l| {
                    allocator.free(l);
                }
                return err;
            };
        }
        return .{ .letters = letters, .frequency = frequency };
    }

    pub fn deinit(self: *@This(), allocator: std.mem.Allocator) void {
        for (self.letters) |letter| {
            allocator.free(letter);
        }
        allocator.free(self.letters);
        allocator.free(self.frequency);
    }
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
    var alphabet = try Alphabet.parse(allocator, alphabet_str);

    const output_file = try cwd.createFile(io, output_file_path, .{});
    defer output_file.close(io);
}
