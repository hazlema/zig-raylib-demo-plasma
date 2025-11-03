const std = @import("std");
const rl = @import("raylib");

pub const flyText = @This();

position: rl.Vector2,
speed: rl.Vector2,
msg: [:0]const u8,
fontSize: i32,
color: rl.Color,
canCollide: bool,
getRect: rl.Rectangle,
getDimensions: rl.Vector2,

// Create the object
pub fn init(pos: f32, color: rl.Color, speed: rl.Vector2, msg: [:0]const u8) flyText {
	var tmp = flyText{
        .msg = msg,
        .fontSize = 32,
        .color = color,
        .speed = rl.Vector2.init(speed.x * 100.0, speed.y * 100.0), // Scale to reasonable pixel speed

        //* auto compued *//
		.position = rl.Vector2.init(pos, pos),
		.canCollide = true,
		.getRect = rl.Rectangle.init(0, 0, 0, 0),
		.getDimensions = rl.Vector2.zero(),

    };

    tmp.setMessage(msg);
	return tmp;
}

// Measures the string
pub fn computeDimensions(self: *flyText) void {
    const width = @as(f32, @floatFromInt(rl.measureText(self.msg, self.fontSize)));
    const height = @as(f32, @floatFromInt(self.fontSize));

	self.getDimensions = rl.Vector2.init(width, height);
}

// Returns the rectangle
pub fn computeRect(self: *flyText) void {
	self.getRect = rl.Rectangle.init(
		self.position.x,
		self.position.y, 
		self.getDimensions.x,
		self.getDimensions.y
	);
}

// change text
pub fn setMessage(self: *flyText, new_msg: [:0]const u8) void {
	self.msg = new_msg;
	self.computeDimensions();
	self.computeRect();
}

// Update it's position
pub fn update(self: *flyText) void {
    const delta = rl.getFrameTime();
    const dims = self.getDimensions;
    var change: i8 = 0;

    // check extents
    const nextX = self.position.x + (self.speed.x * delta);
    const nextY = self.position.y + (self.speed.y * delta);

    if (nextX + dims.x >= 800 or nextX <= 0) {
        self.speed.x *= -1;
        change = 1;
    }

    if (nextY + dims.y >= 600 or nextY <= 0) {
        self.speed.y *= -1;
        change = -1;
    }

    // set position
    self.position.x = self.position.x + (self.speed.x * delta);
    self.position.y = self.position.y + (self.speed.y * delta);
	self.computeRect();

    // Display debug?
    if (change != 0) {
        const axis = if (change == 1) "x" else "y";
        std.debug.print("Axis: {s}, x: {d:.2}, y: {d:.2}, Rect: {any}, speedX: {d:.2}, speedY: {d:.2}\n", .{ axis, self.position.x, self.position.y, self.getRect, self.speed.x, self.speed.y });
    }
}

// Draw the text
pub fn draw(self: *const flyText) void {
    rl.drawText(self.msg, @intFromFloat(self.position.x), @intFromFloat(self.position.y), self.fontSize, self.color);
}
