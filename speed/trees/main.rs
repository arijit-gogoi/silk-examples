// Binary trees (the Benchmarks Game algorithm): millions of small heap allocations and frees.
// Each node owns its children through Box, and dropping a tree frees every node. Prints the sum
// of the node counts of every tree built.
const MIN_DEPTH: u32 = 4;
const MAX_DEPTH: u32 = 15;

struct Node { left: Option<Box<Node>>, right: Option<Box<Node>> }

fn build(depth: u32) -> Node {
    if depth == 0 {
        return Node { left: None, right: None };
    }
    Node { left: Some(Box::new(build(depth - 1))), right: Some(Box::new(build(depth - 1))) }
}

fn count(n: &Node) -> u64 {
    1 + n.left.as_deref().map_or(0, count) + n.right.as_deref().map_or(0, count)
}

fn main() {
    let mut total = count(&build(MAX_DEPTH + 1));
    let long_lived = build(MAX_DEPTH);
    let mut depth = MIN_DEPTH;
    while depth <= MAX_DEPTH {
        let iterations = 1u32 << (MAX_DEPTH - depth + MIN_DEPTH);
        for _ in 0..iterations {
            total += count(&build(depth));
        }
        depth += 2;
    }
    total += count(&long_lived);
    println!("{total}");
}
