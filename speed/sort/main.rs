// Sorts COUNT pseudo-random u32 values with each language's standard stable sort: Silk
// List.sort, C qsort (not stable; the only sort in the C library) and Rust slice::sort.
// Prints a hash of the sorted values, so every language must produce the same order.
const COUNT: usize = 3_000_000;

fn main() {
    let mut values = Vec::with_capacity(COUNT);
    let mut x = 1u32;
    for _ in 0..COUNT {
        x = x.wrapping_mul(1664525).wrapping_add(1013904223);
        values.push(x);
    }
    values.sort();
    let hash = values.iter().fold(0u64, |h, &v| h.wrapping_mul(31).wrapping_add(v as u64));
    println!("{hash}");
}
