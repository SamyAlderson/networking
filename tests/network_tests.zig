const std = @import("std");

test "basic_socket_creation" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var socket = try allocator.create(std.net.Socket);
    defer allocator.destroy(socket);

    try socket.setAddress(std.net.Address("localhost", 8080));
    try socket.bind();
    try socket.listen(5);

    try socket.accept();

    try socket.close();
}

test "socket_connect" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var socket = try allocator.create(std.net.Socket);
    defer allocator.destroy(socket);

    try socket.setAddress(std.net.Address("localhost", 8080));
    try socket.connect();

    var result = try socket.write(allocator, "hello");
    _ = result;

    var response = try socket.read();
    try std.testing.expectEqualStrings("world", response);

    try socket.close();
}

test "socket_listen" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var socket = try allocator.create(std.net.Socket);
    defer allocator.destroy(socket);

    try socket.setAddress(std.net.Address("localhost", 8080));
    try socket.listen(5);

    var client_socket = try allocator.create(std.net.Socket);
    defer allocator.destroy(client_socket);

    try client_socket.setAddress(std.net.Address("localhost", 8080));
    try client_socket.connect();

    try client_socket.write(allocator, "hello");
    var response = try client_socket.read();
    try std.testing.expectEqualStrings("world", response);

    try client_socket.close();
    try socket.accept();
    try socket.close();
}

test "ssl_socket_creation" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var socket = try allocator.create(std.net.SslSocket);
    defer allocator.destroy(socket);

    try socket.setAddress(std.net.Address("localhost", 8080));
    try socket.bind();
    try socket.listen(5);

    try socket.accept();

    try socket.close();
}

test "ssl_socket_connect" {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var socket = try allocator.create(std.net.SslSocket);
    defer allocator.destroy(socket);

    try socket.setAddress(std.net.Address("localhost", 8080));
    try socket.connect();

    var result = try socket.write(allocator, "hello");
    _ = result;

    var response = try socket.read();
    try std.testing.expectEqualStrings("world", response);

    try socket.close();
}