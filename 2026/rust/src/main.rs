mod day04;
mod day08;

fn main() {
    let day = std::env::args().nth(1).unwrap_or("0".to_string());
    match day.as_str() {
        "04" => day04::main(),
        "08" => day08::main(),
        _ => {}
    }
}
