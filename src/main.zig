const std = @import("std");

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();
    const max = try getInput();

    var primes = try getPrimes(allocator, max);
    defer primes.deinit(allocator);

    if (primes.items.len == 0) return;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout = std.fs.File.stdout().writer(&stdout_buffer);
    var output = &stdout.interface;

    try output.print("Displaying {d} prime numbers from 2 to {d}:\n", .{primes.items.len, primes.items[primes.items.len-1]});

    for (primes.items) |prime| {
        try output.print("{d} ", .{prime});
        try output.flush(); // inefficient but this is mainly to learn the ropes of the new system
    }
}

fn getPrimes(allocator: std.mem.Allocator, max: usize) !std.ArrayList(usize) {
    var list: std.ArrayList(usize) = .empty;

    for (2..max+1) |i| {
        if (isPrime(i)) try list.append(allocator, i);
    }

    return list;
}

fn getInput() !usize {
    var stdin_buffer: [10]u8 = undefined;
    var stdout_buffer: [1024]u8 = undefined;

    var stdin = std.fs.File.stdin().reader(&stdin_buffer);
    var stdout = std.fs.File.stdout().writer(&stdout_buffer);

    var line_buffer: [1024]u8 = undefined;
    var w: std.io.Writer = .fixed(&line_buffer);
    var output = &stdout.interface;

    try output.writeAll("Please enter maximum prime seek number: ");
    try output.flush();

    const line_length = try stdin.interface.streamDelimiterLimit(&w, '\n', .unlimited);

    const input_line = line_buffer[0..line_length];

    return std.fmt.parseInt(usize, input_line, 10);
}

fn isPrime(n: usize) bool {
    for (2..n) |i| {
        if (n % i == 0) return false;
    }

    return true;
}