const std = @import("std");

pub fn hexDecode(comptime T: type, buffer: []const u8) T {
    var decoded: T = undefined;
    var i: usize = 0;
    for (buffer) |byte| {
        if (i % 2 == 0) {
            decoded |= @intCast(T, byte) << 4;
        } else {
            decoded |= @intCast(T, byte);
        }
        i += 1;
    }
    return decoded;
}

pub fn hexEncode(comptime T: type, value: T) []const u8 {
    var buffer: [2 * std.math.maxInt(T).bits]u8 = undefined;
    var i: usize = 0;
    for (value) |byte| {
        buffer[i] = @truncate(u8, byte >> 4);
        buffer[i + 1] = @truncate(u8, byte);
        i += 2;
    }
    return buffer[:i];
}

pub fn arrayCopy(array: []anytype, offset: usize) []anytype {
    std.debug.assert(offset + array.len <= array.len);
    return array[offset..];
}

pub fn arrayAppend(array: []anytype, value: anytype) []anytype {
    var new_array = array;
    new_array = new_array ++ value;
    return new_array;
}

test "hex decode" {
    const buffer = "12";
    try std.testing.expectEqual(@as(u16, 18), hexDecode(u16, buffer));
}

test "hex encode" {
    const value = @as(u16, 18);
    try std.testing.expectEqualStrings("12", hexEncode(u16, value));
}

test "array copy" {
    var array = [_]u32{ 1, 2, 3, 4, 5 };
    const new_array = arrayCopy(array, 2);
    try std.testing.expectEqualSlices(u32, &[_]u32{ 3, 4, 5 }, new_array);
}

test "array append" {
    var array = [_]u32{ 1, 2, 3, 4, 5 };
    const new_array = arrayAppend(array, 6);
    try std.testing.expectEqualSlices(u32, &[_]u32{ 1, 2, 3, 4, 5, 6 }, new_array);
}