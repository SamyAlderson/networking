const std = @import("std");

pub fn main() anyerror!void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var server = try startServer(allocator);
    defer server.deinit();

    try server.listen("localhost:8080");

    var client = try startClient(allocator);
    defer client.deinit();

    try client.connect("localhost:8080");

    try client.send("Hello, server!");
    const response = try client.recv();
    std.debug.print("Response from server: {s}\n", .{response});

    try client.close();
    try server.close();
}

// Example server implementation
const Server = struct {
    socket: anytype,

    pub fn init(allocator: std.mem.Allocator) !@This() {
        return Server{
            .socket = try std.net.listenTcp(allocator, std.net.Address.parseIp("localhost:0")),
        };
    }

    pub fn deinit(self: *@This()) void {
        self.socket.close();
    }

    pub fn listen(self: *@This()) !void {
        while (true) {
            const client = try self.socket.accept();
            std.debug.print("New client connection from {s}\n", .{client.peer_addr});
            // Handle client connection
        }
    }

    pub fn close(self: *@This()) void {
        self.socket.close();
    }
};

// Example client implementation
const Client = struct {
    socket: anytype,

    pub fn init(allocator: std.mem.Allocator) !@This() {
        return Client{
            .socket = try std.net.connectTcp(allocator, std.net.Address.parseIp("localhost:8080")),
        };
    }

    pub fn deinit(self: *@This()) void {
        self.socket.close();
    }

    pub fn connect(self: *@This()) !void {
        std.debug.print("Connected to server {s}\n", .{self.socket.peer_addr});
    }

    pub fn send(self: *@This(), message: []const u8) !void {
        try self.socket.writeAll(message);
    }

    pub fn recv(self: *@This()) ![]const u8 {
        var buffer: [1024]u8 = undefined;
        const bytesRead = try self.socket.read(&buffer);
        return buffer[0..bytesRead];
    }

    pub fn close(self: *@This()) void {
        self.socket.close();
    }
};

fn startServer(allocator: std.mem.Allocator) !Server {
    return Server.init(allocator) catch |err| return err;
}

fn startClient(allocator: std.mem.Allocator) !Client {
    return Client.init(allocator) catch |err| return err;
}