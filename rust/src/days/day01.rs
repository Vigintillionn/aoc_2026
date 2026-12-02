use std::cmp::Reverse;

use crate::Solution;

const ID_LIMIT: usize = 1000;
const PLACES: usize = 3;

type IdCounts = [u32; ID_LIMIT];

pub fn solve(input: &str) -> Solution {
    Solution {
        part1: part1(input).to_string(),
        part2: part2(input).to_string(),
    }
}

pub fn part1(input: &str) -> u64 {
    let mut most_common = Podium::default();
    for (id, count) in seen_ids(&count_ids(input)) {
        most_common.offer(count, id);
    }
    most_common.product()
}

pub fn part2(input: &str) -> u64 {
    let mut least_common = Podium::default();
    for (id, count) in seen_ids(&count_ids(input)) {
        least_common.offer(Reverse(count), id);
    }
    least_common.product()
}

fn count_ids(input: &str) -> IdCounts {
    let mut counts = [0; ID_LIMIT];
    let Some(lines) = three_digit_lines(input) else {
        panic!("input is not a list of three-digit ids: {input:?}")
    };

    for &line in lines {
        counts[three_digit_id(line)] += 1;
    }
    counts
}

fn three_digit_lines(input: &str) -> Option<&[[u8; 4]]> {
    let (lines, rest) = input.as_bytes().as_chunks::<4>();
    let first_line_fits = lines.first().is_some_and(|line| line[3] == b'\n');
    (rest.is_empty() && first_line_fits).then_some(lines)
}

fn three_digit_id(line: [u8; 4]) -> usize {
    debug_assert!(
        line[..3].iter().all(u8::is_ascii_digit) && line[3] == b'\n',
        "not a three-digit line: {line:?}"
    );
    let digits = u32::from_le_bytes(line) & 0x000F_0F0F;
    let hundreds = digits & 0xFF;
    let tens = (digits >> 8) & 0xFF;
    let ones = digits >> 16;
    (hundreds * 100 + tens * 10 + ones) as usize
}

fn seen_ids(counts: &IdCounts) -> impl Iterator<Item = (usize, u32)> {
    counts
        .iter()
        .enumerate()
        .filter(|&(_, &count)| count > 0)
        .map(|(id, &count)| (id, count))
}

#[derive(Default)]
struct Podium<Rank> {
    places: [(Rank, u64); PLACES],
    filled: usize,
}

impl<Rank: Ord + Copy> Podium<Rank> {
    fn offer(&mut self, rank: Rank, id: usize) {
        let mut place = self.filled;
        while place > 0 && rank > self.places[place - 1].0 {
            place -= 1;
        }
        if place == PLACES {
            return;
        }
        self.filled = (self.filled + 1).min(PLACES);
        self.places.copy_within(place..self.filled - 1, place + 1);
        self.places[place] = (rank, id as u64);
    }

    fn product(&self) -> u64 {
        self.places[..self.filled]
            .iter()
            .map(|&(_, id)| id)
            .product()
    }
}

#[cfg(test)]
mod tests {
    use crate::{example, input_test};

    const EXAMPLE: &str = "\
057
057
055
057
076
078
057
045
043
078
043
076
043
078
057
045
057
076
043
043
076
";

    example!(test_part1, part1, EXAMPLE, 186276);
    example!(test_part2, part2, EXAMPLE, 193050);

    input_test!("01", 329571312, 158870400);
}
