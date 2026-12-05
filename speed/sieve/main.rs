// Sieve of Eratosthenes over 50 million bytes: indexed loads and stores, so the cost of
// bounds checks shows here. Prints how many primes are below LIMIT.
const LIMIT: usize = 50_000_000;

fn sieve(composite: &mut [u8]) -> u64 {
    let mut count = 0;
    let mut i = 2;
    while i < composite.len() {
        if composite[i] == 0 {
            count += 1;
            let mut j = i * i;
            while j < composite.len() {
                composite[j] = 1;
                j += i;
            }
        }
        i += 1;
    }
    count
}

fn main() {
    let mut composite = vec![0u8; LIMIT];
    println!("{}", sieve(&mut composite));
}
