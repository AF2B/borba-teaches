//! A counter. The file itself is the struct.
const Counter = @This();

count: u32 = 0,

pub fn add(self: *Counter) void {
    self.count += 1;
}
