# networking
A Zig library for building networking applications.

## Installation
To install, run the following command:
```bash
git clone https://github.com/salderson/networking.git
cd networking
zig build install
```
## Usage
```zig
const std = @import("std");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    var allocator = gpa.allocator();

    var tcp_socket = try TCP.createSocket(allocator);
    defer tcp_socket.deinit();

    try tcp_socket.connect("localhost", 8080);
    try tcp_socket.send("hello world");
}
```
## Features
- TCP and UDP socket implementation
- SSL/TLS encryption support
- Async I/O functionality

## Contributing
Contributions are welcome! If you'd like to contribute, please fork the repo and submit a pull request.

## Project Structure
```
networking/
src/
net/
socket.zig
tcp.zig
udp.zig
ssl.zig
io.zig
tests/
main.zig
examples/
main.zig
Cargo.toml
README.md
```
## License
This software is released under the MIT license. See LICENSE for details.

## Copyright (c) 2026, Samy Alderson
All rights reserved.