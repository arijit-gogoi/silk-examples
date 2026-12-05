// Binary trees in a typed arena, the usual Rust idiom without crates: every node of a tree
// lives in one Vec and children are indices into it. The Vec is cleared and reused for the
// next tree, so building a tree after the first allocates nothing. Prints the sum of node counts.
const MIN_DEPTH: u32 = 4;
const MAX_DEPTH: u32 = 15;
const NONE: u32 = u32::MAX;

#[derive(Clone, Copy)]
struct Node { left: u32, right: u32 }

fn build(arena: &mut Vec<Node>, depth: u32) -> u32 {
    let (left, right) = if depth == 0 { (NONE, NONE) } else { (build(arena, depth - 1), build(arena, depth - 1)) };
    arena.push(Node { left, right });
    (arena.len() - 1) as u32
}

fn count(arena: &[Node], n: u32) -> u64 {
    let node = arena[n as usize];
    1 + if node.left == NONE { 0 } else { count(arena, node.left) }
      + if node.right == NONE { 0 } else { count(arena, node.right) }
}

fn tree(arena: &mut Vec<Node>, depth: u32) -> u64 {
    arena.clear();
    let root = build(arena, depth);
    count(arena, root)
}

fn main() {
    let mut arena = Vec::new();
    let mut total = tree(&mut arena, MAX_DEPTH + 1);
    let mut long_arena = Vec::new();
    let long_root = build(&mut long_arena, MAX_DEPTH);
    let mut depth = MIN_DEPTH;
    while depth <= MAX_DEPTH {
        for _ in 0..1u32 << (MAX_DEPTH - depth + MIN_DEPTH) {
            total += tree(&mut arena, depth);
        }
        depth += 2;
    }
    total += count(&long_arena, long_root);
    println!("{total}");
}
