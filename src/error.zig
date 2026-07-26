const std = @import("std");

pub const Error = struct {
    pub const Code = enum(u8) {
        invalid_argument,
        connection_refused,
        connection_reset,
        connection_aborted,
        connection_timed_out,
        host_unreachable,
        unknown,

        pub fn to_string(self: Code) []const u8 {
            return switch (self) {
                .invalid_argument => "invalid argument",
                .connection_refused => "connection refused",
                .connection_reset => "connection reset",
                .connection_aborted => "connection aborted",
                .connection_timed_out => "connection timed out",
                .host_unreachable => "host unreachable",
                .unknown => "unknown",
            };
        }
    };

    pub const Status = enum(u8) {
        success,
        error,
        timeout,
        connection_error,
        unknown,

        pub fn to_string(self: Status) []const u8 {
            return switch (self) {
                .success => "success",
                .error => "error",
                .timeout => "timeout",
                .connection_error => "connection error",
                .unknown => "unknown",
            };
        }
    };

    pub fn error(self: Code, msg: []const u8) ![]const u8 {
        return try std.fmt.allocPrint(allocator, "Error: {}: {}", self.to_string(), msg);
    }

    pub fn status(self: Status, msg: []const u8) ![]const u8 {
        return try std.fmt.allocPrint(allocator, "Status: {}: {}", self.to_string(), msg);
    }
};

test "error" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    try std.testing.expectError([]const u8, Error.error(.invalid_argument, "invalid argument") catch |err| err) == "Error: invalid argument: invalid argument";
    try std.testing.expectError([]const u8, Error.error(.connection_refused, "connection refused") catch |err| err) == "Error: connection refused: connection refused";
}

test "status" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    try std.testing.expectError([]const u8, Error.status(.error, "error") catch |err| err) == "Status: error: error";
    try std.testing.expectError([]const u8, Error.status(.timeout, "timeout") catch |err| err) == "Status: timeout: timeout";
}