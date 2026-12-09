use sscanf::*;
use utils::*;

fn triangle(n: usize) -> (usize, usize) {
    let row = ((2.0 * (n as f64) + 0.25).sqrt() - 0.5).ceil() as usize;
    let prev_triangle_num = (row * (row - 1)) / 2;
    let pos = n - prev_triangle_num;
    (row, pos)
}

fn solve_char(seed: &str, mut pass_pos: usize) -> char {
    while pass_pos > seed.len() {
        let (row, pos) = triangle(pass_pos - seed.len());
        pass_pos = row + (row - pos);
    }
    seed.chars().nth(pass_pos - 1).unwrap()
}

fn password(seed: &str, pass_start: usize, pass_len: usize) -> String {
    (pass_start..pass_start + pass_len)
        .map(|n| solve_char(seed, n))
        .join("")
}

pub fn main() {
    let lines = stdin_lines().collect_vec();
    let seed = sscanf!(lines[0], "Seed: {}", &str).unwrap();
    let start = sscanf!(lines[1], "Password start: {}", usize).unwrap();
    let len = sscanf!(lines[2], "Password length: {}", usize).unwrap();

    println!("{}", password(seed, start, len));
    println!("{}", password(seed, start + 100000000000000, len));
}
