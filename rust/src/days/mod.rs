pub mod day01;
pub mod day02;
// [IMPORT_MARKER]

pub fn get_solver(day: u8) -> Option<fn(&str) -> crate::Solution> {
    match day {
        1 => Some(day01::solve),
        2 => Some(day02::solve),
        // [MATCH_MARKER]
        _ => None,
    }
}

pub fn get_parts(day: u8) -> Option<[crate::Part; 2]> {
    match day {
        1 => Some(crate::parts!(day01)),
        2 => Some(crate::parts!(day02)),
        // [PARTS_MARKER]
        _ => None,
    }
}
