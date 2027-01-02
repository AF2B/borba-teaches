// Goes after the source of an episode, before the commands of its lesson, and
// writes the value of each command the way it looks in source code.

const @"session std" = @import("std");

const @"session print" = @"session std".debug.print;

fn @"session show"(value: anytype) void {
    const print_value = @"session print";
    const T = @TypeOf(value);
    switch (@typeInfo(T)) {
        .void => print_value("{{}}", .{}),
        .error_union => if (value) |payload| {
            @"session show"(payload);
        } else |err| {
            print_value("error.{s}", .{@errorName(err)});
        },
        .error_set => print_value("error.{s}", .{@errorName(value)}),
        .optional => if (value) |payload| {
            @"session show"(payload);
        } else {
            print_value("null", .{});
        },
        .type => print_value("{s}", .{@typeName(value)}),
        .float, .comptime_float => print_value("{d}", .{value}),
        .enum_literal => print_value(".{s}", .{@tagName(value)}),
        .@"enum" => |info| if (info.mode == .exhaustive) {
            print_value(".{s}", .{@tagName(value)});
        } else {
            print_value("{any}", .{value});
        },
        .pointer => |info| switch (info.size) {
            .slice => @"session list"(value),
            .one => if (@typeInfo(info.child) == .array) {
                @"session list"(value[0..]);
            } else {
                @"session show"(value.*);
            },
            .many, .c => print_value("{s}", .{@typeName(T)}),
        },
        .array => @"session list"(value[0..]),
        .@"struct" => |info| {
            print_value(".{{", .{});
            inline for (info.field_names, 0..) |name, index| {
                print_value("{s}", .{if (index == 0) " " else ", "});
                if (!info.is_tuple) print_value(".{s} = ", .{name});
                @"session show"(@field(value, name));
            }
            print_value(" }}", .{});
        },
        .@"union" => |info| if (info.tag_type == null) {
            print_value("{any}", .{value});
        } else switch (value) {
            inline else => |payload, tag| if (@TypeOf(payload) == void) {
                print_value(".{s}", .{@tagName(tag)});
            } else {
                print_value(".{{ .{s} = ", .{@tagName(tag)});
                @"session show"(payload);
                print_value(" }}", .{});
            },
        },
        else => print_value("{any}", .{value}),
    }
}

/// Shows the value of a command, when it has one.
fn @"session answer"(value: anytype) void {
    switch (@typeInfo(@TypeOf(value))) {
        .void => return,
        .error_union => |info| if (info.payload == void) {
            value catch |err| @"session show"(err);
            return;
        },
        else => {},
    }
    @"session show"(value);
}

/// Bytes may be letters or plain numbers. Control codes say that they are numbers.
fn @"session is text"(bytes: []const u8) bool {
    for (bytes) |byte| {
        if (byte < ' ' and byte != '\n' and byte != '\t') return false;
    }
    return @"session std".unicode.utf8ValidateSlice(bytes);
}

fn @"session list"(items: anytype) void {
    const print_value = @"session print";
    if (@"session std".meta.Elem(@TypeOf(items)) == u8 and @"session is text"(items)) {
        return print_value("\"{s}\"", .{items});
    }
    print_value("{{", .{});
    for (items, 0..) |item, index| {
        print_value("{s}", .{if (index == 0) " " else ", "});
        @"session show"(item);
    }
    print_value("{s}", .{if (items.len == 0) "}" else " }"});
}
