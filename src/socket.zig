const std = @import("std");

pub const Socket = struct {
    sock: anytype,

    fn create(addr: []const u8, port: u16, family: std.net.AddressFamily) !Socket {
        // TODO: handle different address families
        var socket = try std.net.getsockopt(std.net.AddressFamily.any, std.net.SocketType.stream, 0);
        var sock = try std.net.connect(addr, port);
        return Socket{ .sock = sock };
    }

    fn bind(self: *Socket, addr: []const u8, port: u16) !void {
        try std.net.bind(addr, port);
    }

    fn listen(self: *Socket, backlog: u32) !void {
        try std.net.listen(backlog);
    }

    fn accept(self: *Socket) !Socket {
        return Socket{ .sock = try std.net.accept(self.sock) };
    }

    fn send(self: *Socket, buf: []const u8) !void {
        try std.net.send(self.sock, buf);
    }

    fn recv(self: *Socket, buf: []u8) !u32 {
        return try std.net.recv(self.sock, buf);
    }

    fn close(self: *Socket) void {
        std.net.close(self.sock);
    }
};

test "socket" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var socket = try Socket.create("127.0.0.1", 8080, std.net.AddressFamily.any);
    defer socket.close();

    try socket.bind("127.0.0.1", 8080);
    try socket.listen(10);

    var client_socket = try socket.accept();
    defer client_socket.close();

    var message = try allocator.alloc(u8, 10);
    try message[0..5].* = 'h' + 'e' + 'l' + 'l' + 'o';
    try client_socket.send(message);

    var read_buf: [10]u8 = undefined;
    _ = try client_socket.recv(&read_buf);
    try std.testing.expectEqualStrings("hello", std.mem.asSlice(u8, read_buf));

    allocator.free(message);
}
```

```zig
const std = @import("std");

test "socket errors" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var socket = try Socket.create("127.0.0.1", 8080, std.net.AddressFamily.any);
    defer socket.close();

    try socket.bind("127.0.0.1", 8080);
    try socket.listen(10);

    var client_socket = try socket.accept();
    defer client_socket.close();

    // Try to close the socket before sending data
    socket.close();
    defer client_socket.close();

    var message = try allocator.alloc(u8, 10);
    try message[0..5].* = 'h' + 'e' + 'l' + 'l' + 'o';
    try client_socket.send(message);

    allocator.free(message);

    try std.testing.expectError(std.io.ErrClosed, client_socket.recv(&[10]u8{ 0 }));
}