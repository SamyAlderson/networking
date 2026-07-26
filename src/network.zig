const std = @import("std");

pub fn Network(comptime family: u32) type {
    return struct {
        sock: std.os.socket_t,
        fd: std.os.fd_t,

        fn openSocket(family: u32) !std.os.socket_t {
            return std.os.socket(family, std.os.SOCK_STREAM, 0) catch |err| std.debug.panic("Failed to open socket: {s}", .{@errorName(err)});
        }

        pub fn init(self: *Network) !void {
            self.sock = try openSocket(family);
            self.fd = self.sock;
        }

        pub fn close(self: *Network) void {
            std.os.close(self.fd);
        }
    };
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = &gpa.allocator;

    var network = try Network(std.os.AF_INET).init();
    defer network.close();

    std.debug.print("Socket FD: {d}\n", .{network.fd});
}

const testing = @import("testing");

test "network creation" {
    var network = try Network(std.os.AF_INET).init();
    defer network.close();

    try testing.expect(network.fd > 0);
}