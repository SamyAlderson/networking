const std = @import("std");

pub fn aio() !void {
    const aio_impl = async_io_impl();
    try aio_impl.init();

    while (true) {
        const event = aio_impl.next_event();
        switch (event.kind) {
            .read => {
                const buf = try aio_impl.read_buffer();
                const read_len = try buf.read(0, 1024);
                if (read_len == 0) break;
                std.debug.print("read {} bytes\n", .{read_len});
            },
            .write => {
                const buf = try aio_impl.write_buffer();
                try buf.write(0, "hello world");
                std.debug.print("wrote {} bytes\n", .{buf.len});
            },
            .shutdown => {
                std.debug.print("shutdown\n", .{});
                break;
            },
        }
    }
}

const async_io_impl = struct {
    io: std.fs.File,

    pub fn init(self: *async_io_impl) !void {
        self.io = try std.fs.cwd().openFile("test.txt", .{});
        try self.io.seekTo(0, .End);
    }

    pub fn next_event(self: async_io_impl) !async_io_event {
        while (true) {
            var buf: [1024]u8 = undefined;
            const read_len = try self.io.read(&buf);
            if (read_len == 0) {
                return .{ .kind = .shutdown };
            } else {
                var event = async_io_event{
                    .kind = .read,
                    .data = buf[0..read_len],
                };
                return event;
            }
        }
    }

    pub fn read_buffer(self: async_io_impl) !std.io.Buffer {
        return std.io.buffer.init(1024);
    }

    pub fn write_buffer(self: async_io_impl) !std.io.Buffer {
        return std.io.buffer.init(1024);
    }
};

const async_io_event = struct {
    kind: async_io_event_kind,
    data: []u8,

    pub fn init(allocator: std.mem.Allocator, kind: async_io_event_kind, data: []u8) !async_io_event {
        return async_io_event{
            .kind = kind,
            .data = allocator.dupe(u8, data),
        };
    }
};

const async_io_event_kind = enum {
    read,
    write,
    shutdown,
};

test "aio" {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = &arena.allocator;
    const aio = try std.testing.allocator.create(async_io_impl);
    defer aio.destroy();
    try aio.init();
    var event = try aio.next_event();
    try std.testing.expectEqual(@as(async_io_event_kind, .read), event.kind);
}