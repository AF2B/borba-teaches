//! Enums: a closed list of possible values.
const std = @import("std");

const Status = enum {
    draft,
    paid,
    shipped,
    cancelled,

    /// Whether the order can still change.
    fn isOpen(self: Status) bool {
        return switch (self) {
            .draft, .paid => true,
            .shipped, .cancelled => false,
        };
    }

    /// The name that a person reads.
    fn label(self: Status) []const u8 {
        return switch (self) {
            .draft => "rascunho",
            .paid => "pago",
            .shipped => "enviado",
            .cancelled => "cancelado",
        };
    }
};

const HttpCode = enum(u16) {
    ok = 200,
    not_found = 404,
    _,
};

const Light = enum { green, yellow, red };

/// The next colour of a traffic light.
fn next(light: Light) Light {
    return switch (light) {
        .green => .yellow,
        .yellow => .red,
        .red => .green,
    };
}

/// Reads a status from its name in the code.
fn parseStatus(text: []const u8) ?Status {
    return std.meta.stringToEnum(Status, text);
}

const State = enum { start, word, done };

/// How many words a text has.
fn countWords(text: []const u8) u32 {
    var index: usize = 0;
    var words: u32 = 0;
    state: switch (State.start) {
        .start => {
            if (index == text.len) continue :state .done;
            if (text[index] != ' ') {
                words += 1;
                continue :state .word;
            }
            index += 1;
            continue :state .start;
        },
        .word => {
            index += 1;
            if (index == text.len) continue :state .done;
            continue :state if (text[index] == ' ') .start else .word;
        },
        .done => return words,
    }
}

pub fn main() void {
    const status: Status = .paid;
    std.debug.print("{s}, aberto: {any}\n", .{ status.label(), status.isOpen() });
    std.debug.print("lido: {any}\n", .{parseStatus("shipped") == .shipped});
    std.debug.print("404: {d}\n", .{@backingInt(HttpCode.not_found)});
    std.debug.print("depois do vermelho: {s}\n", .{@tagName(next(.red))});
    std.debug.print("palavras: {d}\n", .{countWords("  um dois  três ")});
}
