const std = @import("std");

pub const SSLContext = struct {
    ctx: *std.crypto.tls.Context,
    cert: []const u8,
    key: []const u8,

    fn init(allocator: *std.mem.Allocator) !*SSLContext {
        var ctx = try allocator.create(SSLContext);
        ctx.* = SSLContext{
            .ctx = try std.crypto.tls.Context.init(),
            .cert = "",
            .key = "",
        };
        return ctx;
    }
};

pub const SSL = struct {
    ctx: *SSLContext,
    socket: *std.net.Socket,

    fn init(allocator: *std.mem.Allocator, socket: *std.net.Socket) !*SSL {
        var ssl = try allocator.create(SSL);
        ssl.* = SSL{
            .ctx = try SSLContext.init(allocator),
            .socket = socket,
        };
        return ssl;
    }
};

pub fn connect(allocator: *std.mem.Allocator, server: []const u8, port: u16) !void {
    var socket = try std.net.connectToAddress(allocator, server, port);
    defer socket.deinit();

    var ssl = try SSL.init(allocator, &socket);
    defer ssl.deinit();

    _ = try ssl.ctx.ctx.handshake(ssl.ctx.ctx, &ssl.socket);
}

pub fn deinit(ssl: *SSL) void {
    ssl.ctx.deinit();
    std.debug.print("SSL connection closed\n", .{});
}

test "SSL connect" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var server = "localhost";
    var port = 443;

    try connect(allocator, server, port);
}

test "SSL connect fails" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var server = "non-existent-server";
    var port = 443;

    try std.testing.expectError(std.os.Error, connect, allocator, server, port);
}