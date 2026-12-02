use crate::Solution;

const WAYPOINTS: &[u8; COLORS] = b"roygbv";
const COLORS: usize = 6;
const RED: usize = 0;
const FULL_LAP: u64 = COLORS as u64;
const NOT_A_COLOR: u8 = u8::MAX;

const POSITION: [u8; 256] = {
    let mut table = [NOT_A_COLOR; 256];
    let mut position = 0;
    while position < COLORS {
        table[WAYPOINTS[position] as usize] = position as u8;
        position += 1;
    }
    table
};

pub fn solve(input: &str) -> Solution {
    Solution {
        part1: part1(input).to_string(),
        part2: part2(input).to_string(),
    }
}

pub fn part1(input: &str) -> u64 {
    let mut here = RED as u8;
    let mut laps = 0;
    for next in positions(input) {
        laps += u64::from(next <= here);
        here = next;
    }
    FULL_LAP * laps + u64::from(here)
}

pub fn part2(input: &str) -> u64 {
    let mut remaining = color_counts(input);
    let stops: u64 = remaining.iter().sum();
    let mut here = RED;
    let mut shortfall = 0;
    loop {
        remaining[here] = 0;
        let Some(step_back) = (1..COLORS).find(|&step| remaining[behind(here, step)] > 0) else {
            break;
        };
        here = behind(here, step_back);
        shortfall += step_back as u64;
    }
    FULL_LAP * stops - shortfall
}

fn behind(here: usize, step: usize) -> usize {
    (here + COLORS - step) % COLORS
}

fn program(input: &str) -> &[u8] {
    input.as_bytes().trim_ascii()
}

fn positions(input: &str) -> impl Iterator<Item = u8> {
    program(input)
        .iter()
        .map(|&waypoint| POSITION[waypoint as usize])
}

fn color_counts(input: &str) -> [u64; COLORS] {
    WAYPOINTS.map(|color| {
        program(input)
            .chunks(u8::MAX as usize)
            .map(|chunk| u64::from(count_in_chunk(chunk, color)))
            .sum()
    })
}

fn count_in_chunk(chunk: &[u8], color: u8) -> u8 {
    chunk
        .iter()
        .fold(0, |count, &waypoint| count + u8::from(waypoint == color))
}

#[cfg(test)]
mod tests {
    use crate::{example, input_test};

    example!(test_part1_obbvb, part1, "obbvb", 16);
    example!(test_part1_roygbv, part1, "roygbv", 11);
    example!(test_part1_vbgyor, part1, "vbgyor", 30);
    example!(test_part1_vvvvvv, part1, "vvvvvv", 35);

    example!(test_part2_rybryb, part2, "rybryb", 32);
    example!(test_part2_vrvbvg, part2, "vrvbvg", 33);
    example!(test_part2_groovyyoyo, part2, "groovyyoyo", 55);
    example!(test_part2_roygbv_x3, part2, "roygbvroygbvroygbv", 103);

    input_test!("02", 3568, 5845);
}
