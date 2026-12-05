use utils::*;

pub fn main() {
    let lines = stdin_lines().collect_vec();
    println!("{}", lines.iter().map_sum(|line| instructions(line)));
    println!("{}", instructions(&lines.join("")));
}

fn instructions(barcode: &str) -> usize {
    let chars = barcode.chars().collect_vec();
    (1..chars.len())
        .find(|&len| {
            (0..len).all(|i| {
                let elements = chars.iter().skip(i).step_by(len);
                elements.filter(|&&c| c != '?').all_equal()
            })
        })
        .unwrap_or(barcode.len())
}
