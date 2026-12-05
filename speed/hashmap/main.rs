// Hash map of u64 keys: COUNT inserts into a map that starts empty and grows, then 2 * COUNT
// lookups, half hits and half misses. All three languages use the same splitmix64 hash
// (Silk's Hash.mix), so this compares the table code, not the hash. Prints the sum of the values
// found and the map length. Rust uses std's HashMap (SwissTable) with that hash.
use std::collections::HashMap;
use std::hash::{BuildHasherDefault, Hasher};

const COUNT: u64 = 1_000_000;

#[derive(Default)]
struct Mix(u64);

impl Hasher for Mix {
    fn finish(&self) -> u64 {
        let mut z = self.0.wrapping_add(17).wrapping_add(11400714819323198485);
        z = (z ^ (z >> 30)).wrapping_mul(13787848793156543929);
        z = (z ^ (z >> 27)).wrapping_mul(10723151780598845931);
        z ^ (z >> 31)
    }
    fn write(&mut self, _: &[u8]) { unreachable!() }
    fn write_u64(&mut self, v: u64) { self.0 = v; }
}

fn next(x: u64) -> u64 { x.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407) }

fn main() {
    let mut map: HashMap<u64, u64, BuildHasherDefault<Mix>> = HashMap::default();
    let mut x = 1u64;
    for i in 0..COUNT { x = next(x); map.insert(x >> 24, i); }
    let mut sum = 0u64;
    x = 1;
    for _ in 0..2 * COUNT { x = next(x); sum += map.get(&(x >> 24)).copied().unwrap_or(0); }
    println!("{} {}", sum, map.len());
}
