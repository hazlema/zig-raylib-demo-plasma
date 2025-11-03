const std = @import("std");
const rl = @import("raylib");
const flyText = @import("flyText.zig");

var rng: std.Random.DefaultPrng = undefined;
var impact: rl.Sound = undefined;
var plasmaShader: rl.Shader = undefined;

//****************************************
//* Animation stuff
//****************************************
pub fn rndVec() rl.Vector2 {
    const signx: f32 = if (rng.random().float(f32) <= 0.5) 1.0 else -1.0;
    const signy: f32 = if (rng.random().float(f32) <= 0.5) 1.0 else -1.0;

    return rl.Vector2.init((rng.random().float(f32) * 0.9 + 0.5) * signx, (rng.random().float(f32) * 0.9 + 0.5) * signy);
}

pub fn flipSpeed(speed: rl.Vector2) rl.Vector2 {
    return rl.Vector2.init(speed.x * -1, speed.y * -1);
}

//****************************************
//* Update functions
//****************************************
pub fn doUpdates(txt: []flyText) void {
    for (txt) |*text| {
        text.update();
    }
}

pub fn doDraw(txt: []flyText) void {
    // Update shader uniforms
    const timeLoc = rl.getShaderLocation(plasmaShader, "time");
    const resolutionLoc = rl.getShaderLocation(plasmaShader, "resolution");

    // Wrap time to prevent floating point precision issues
    const rawTime = rl.getTime();
    const time: f32 = @floatCast(@mod(rawTime, 6283.0)); // Keep time in reasonable range (2*pi*1000)
    const screenWidth = rl.getScreenWidth();
    const screenHeight = rl.getScreenHeight();

    rl.setShaderValue(plasmaShader, timeLoc, &time, rl.ShaderUniformDataType.float);
    rl.setShaderValue(plasmaShader, resolutionLoc, &[_]f32{ @floatFromInt(screenWidth), @floatFromInt(screenHeight) }, rl.ShaderUniformDataType.vec2);

    // Draw plasma background
    rl.beginShaderMode(plasmaShader);
    rl.drawRectangle(0, 0, screenWidth, screenHeight, rl.Color.white);
    rl.endShaderMode();

    // Draw FPS (Raylib has a built-in function for this!)
    rl.drawFPS(10, 10);

    for (txt) |text| {
        text.draw();
    }
}

//****************************************
//* Collisions
//****************************************
pub fn isCollision(txt: []flyText) void {
    // Cache rectangles to avoid recalculating
    var rects: [10]rl.Rectangle = undefined; // Preallocate max size

    // Get all rectangles once
    for (txt, 0..) |text, i| {
        rects[i] = text.getRect;
    }

    // Track which objects are currently colliding
    var has_collision: [10]bool = [_]bool{false} ** 10;

    // Compare each pair
    for (txt, 0..) |*source, i| {
        for (txt[i + 1 ..], i + 1..) |*target, j| {
            if (rl.checkCollisionRecs(rects[i], rects[j])) {
                // Collision detected
                has_collision[i] = true;
                has_collision[j] = true;

                if (source.canCollide and target.canCollide) {
                    std.debug.print("Objects collided: {s} and {s}\n", .{ source.msg, target.msg });
                    source.canCollide = false;
                    target.canCollide = false;

                    source.fontSize -= 1;
                    target.fontSize -= 1;

					if (source.fontSize <= 10) { source.fontSize = 32; }
					if (target.fontSize <= 10) { target.fontSize = 32; }

                    source.computeDimensions();
                    target.computeDimensions();

                    source.speed = flipSpeed(source.speed);
                    target.speed = flipSpeed(target.speed);

                    rl.playSound(impact);
                    rl.playSound(impact);

                    const tmp = source.color;
                    source.color = target.color;
                    target.color = tmp;
                }
            }
        }
    }

    // Re-enable collision detection only for objects not currently colliding
    for (txt, 0..) |*text, i| {
        if (!has_collision[i]) {
            text.canCollide = true;
        }
    }
}

// Root
pub fn main() !void {
    // Init Raylib
    rl.initWindow(800, 600, "Playground");
    rl.initAudioDevice(); // Call once at startup
    rl.setTargetFPS(60);

    // load sounds
    impact = try rl.loadSound("zig-out/bin/impact.mp3");

    // load plasma shader
    plasmaShader = try rl.loadShader("resources/plasma.vs", "resources/plasma.fs");

    // Define clean up
    defer rl.closeWindow();
    defer rl.unloadSound(impact);
    defer rl.unloadShader(plasmaShader);
    defer rl.closeAudioDevice();

    // Init Random
    rng = std.Random.DefaultPrng.init(blk: {
        var seed: u64 = undefined;
        std.posix.getrandom(std.mem.asBytes(&seed)) catch @panic("Failed to get random seed");
        break :blk seed;
    });

    // Create objects
    var txt = [_]flyText{ flyText.init(20, rl.Color.gold, rndVec(), "Hello"), flyText.init(120, rl.Color.green, rndVec(), "WAVE"), flyText.init(220, rl.Color.blue, rndVec(), "Goodbye"), flyText.init(320, rl.Color.orange, rndVec(), "Testing"), flyText.init(420, rl.Color.purple, rndVec(), "Itertating"), flyText.init(520, rl.Color.red, rndVec(), "Refactoring") };

    // Gamee Loop
    while (!rl.windowShouldClose()) {
        doUpdates(&txt);
        isCollision(&txt);

        rl.beginDrawing();
        defer rl.endDrawing();

        doDraw(&txt);
    }
}
