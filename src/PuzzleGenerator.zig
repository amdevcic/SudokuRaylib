const std = @import("std");
const PuzzleGrid = @import("PuzzleGrid.zig");

/// Fill a PuzzleGrid object with a random puzzle and
/// adjust board properties as needed
pub fn populateGrid(grid: *PuzzleGrid) void {
    grid.values = generatePuzzle();
    for (0..9) |i| {
        for (0..9) |j| {
            const val = grid.values[i][j];
            if (val > 0) {
                grid.fixed[i][j] = true;
                grid.complete[val - 1] += 1;
            }
        }
    }
}

/// Generate a sudoku puzzle with a single solution
pub fn generatePuzzle() [9][9]u8 {
    var out: [9][9]u8 = generateSolvedPuzzle();
    // var out: [9][9]u8 = .{.{0} ** 9} ** 9;
    var removed: u8 = 0;
    var rng = std.Random.DefaultPrng{ .s = .{ 1, 2, 3, 1 } };
    const rand = rng.random();
    while (removed < 40) {
        const i = rand.int(u8) % 9;
        const j = rand.int(u8) % 9;
        if (out[i][j] == 0) continue;
        const temp: u8 = out[i][j];
        out[i][j] = 0;
        if (hasSingleSolution(&out, 0)) {
            removed += 1;
            continue;
        }
        out[i][j] = temp;
    }
    std.debug.print("has single solution: {}\n", .{hasSingleSolution(&out, 0)});
    return out;
}

/// Generate a filled 9x9 grid of numbers
/// that make a valid sudoku puzzle.
pub fn generateSolvedPuzzle() [9][9]u8 {
    var rng = std.Random.DefaultPrng{ .s = .{ 1, 2, 3, 1 } };
    const rand = rng.random();

    var out: [9][9]u8 = .{.{0} ** 9} ** 9;
    var buf: [9]u8 = .{ 1, 2, 3, 4, 5, 6, 7, 8, 9 };

    for (0..3) |i| {
        const j = 3 * i;
        rand.shuffleWithIndex(u8, &buf, u8);

        @memcpy(out[j][j .. j + 3], buf[0..3]);
        @memcpy(out[j + 1][j .. j + 3], buf[3..6]);
        @memcpy(out[j + 2][j .. j + 3], buf[6..9]);
    }

    _ = recursiveSolver(&out, 0);

    return out;
}

/// Returns true if sudoku giver by arr has exactly one solution,
/// or false if there are none or multiple
pub fn hasSingleSolution(arr: *[9][9]u8, pos: u8) bool {
    if (pos >= 9 * 9) return true;

    const i = @divFloor(pos, 9);
    const j = @mod(pos, 9);
    if (arr[i][j] != 0) return hasSingleSolution(arr, pos + 1);

    var foundSolution = false;
    for (0..9) |num| {
        if (!canPlace(arr, i, j, @intCast(num + 1))) {
            continue;
        }
        arr[i][j] = @intCast(num + 1);
        const temp = hasSingleSolution(arr, pos + 1);
        arr[i][j] = 0;
        if (temp == false) return false;
        if (foundSolution and temp) {
            return false;
        } else {
            foundSolution = temp;
        }
    }

    return foundSolution;
}

/// Brute force recursive solver
pub fn recursiveSolver(arr: *[9][9]u8, pos: u8) bool {
    if (pos >= 9 * 9) return true;

    const i = @divFloor(pos, 9);
    const j = @mod(pos, 9);
    if (arr[i][j] != 0) return recursiveSolver(arr, pos + 1);

    for (0..9) |num| {
        if (!canPlace(arr, i, j, @intCast(num + 1))) continue;
        arr[i][j] = @intCast(num + 1);
        if (recursiveSolver(arr, pos + 1)) return true;
        arr[i][j] = 0;
    }

    return false;
}

/// Returns true if num can be placed in row r and column c
pub fn canPlace(arr: *[9][9]u8, r: usize, c: usize, num: u8) bool {
    for (0..9) |i| {
        const box_r: u8 = @intCast(@divFloor(r, 3) * 3 + @divFloor(i, 3));
        const box_c: u8 = @intCast(@divFloor(c, 3) * 3 + i % 3);

        if (arr[r][i] == num) return false;
        if (arr[i][c] == num) return false;
        if (arr[box_r][box_c] == num) return false;
    }
    return true;
}
