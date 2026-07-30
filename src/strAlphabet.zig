const std = @import("std");
fn u8SliceLessThen(_: void, lhs: []const u8, rhs: []const u8) bool {
    return std.mem.order(u8, lhs, rhs);
}

const Alphabet = struct {
    const Char = struct {
        char: []const u8,
        frequency: f64,
        pub fn lessThan(_: void, lhs: @This(), rhs: @This()) bool {
            return std.mem.order(u8, lhs.char, rhs.char) == .lt;
        }
    };
    const JsonFormat = struct {
        chars: []Char,
    };

    chars: [][]const u8,
    frequency: []f64,

    pub const ParseError = std.json.ParseError(std.json.Scanner);

    pub fn parse(allocator: std.mem.Allocator, slice: []const u8) ParseError!@This() {
        const parsed = try std.json.parseFromSlice(JsonFormat, allocator, slice, .{});
        defer parsed.deinit();
        const json = parsed.value;
        std.sort.pdq(Char, json.chars, {}, Char.lessThan);
        const chars = try allocator.alloc([]const u8, json.chars.len);
        errdefer allocator.free(chars);
        const frequency = try allocator.alloc(f64, json.chars.len);
        errdefer allocator.free(frequency);
        for (json.chars, 0..) |char, i| {
            frequency[i] = char.frequency;
            chars[i] = allocator.dupe(u8, char.char) catch |err| {
                for (chars[0..i]) |l| {
                    allocator.free(l);
                }
                return err;
            };
        }
        return .{ .chars = chars, .frequency = frequency };
    }

    pub fn deinit(self: *@This(), allocator: std.mem.Allocator) void {
        for (self.chars) |char| {
            allocator.free(char);
        }
        allocator.free(self.chars);
        allocator.free(self.frequency);
    }

    pub const Counter = struct {
        chars: []const []const u8,
        frequency: []f64,
        pub fn from_alphabet(allocator: std.mem.Allocator, alphabet: *const Alphabet) std.mem.Allocator!@This() {
            const self = @This(){
                .chars = alphabet.chars,
                .frequency = allocator.alloc(f64, alphabet.frequency.len),
            };
            @memset(self.frequency, 0);
        }
        pub fn deinit(self: *@This(), allocator: std.mem.Allocator) void {
            allocator.free(self.frequency);
        }

        // fn findFirstWithPrefix
        //     pub fn starts_with_count(self: *const @This(), slice: []const u8) usize {}
    };
};
