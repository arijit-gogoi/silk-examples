// Counts one letter in a 16 MiB buffer of pseudo-random lowercase letters, PASSES times with a
// different letter each pass: a plain scalar loop over bytes, which the compiler vectorizes.
// Prints the total count.
const SIZE: usize = 16_777_216;
const PASSES: u32 = 20;

fn count_byte(text: &[u8], needle: u8) -> u64 {
    text.iter().filter(|&&b| b == needle).count() as u64
}

fn main() {
    let mut text = vec![0u8; SIZE];
    let mut x = 7u32;
    for b in text.iter_mut() {
        x = x.wrapping_mul(1664525).wrapping_add(1013904223);
        *b = 97 + ((x >> 24) % 26) as u8;
    }
    let total: u64 = (0..PASSES).map(|p| count_byte(&text, 97 + (p % 26) as u8)).sum();
    println!("{total}");
}
