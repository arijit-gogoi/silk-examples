// Binary trees (the Benchmarks Game algorithm): millions of small heap allocations and frees.
// Each node owns its children through malloc, and freeing a tree frees every node. Prints the
// sum of the node counts of every tree built.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define MIN_DEPTH 4
#define MAX_DEPTH 15

typedef struct Node { struct Node *left, *right; } Node;

static Node *build(unsigned depth) {
  Node *n = malloc(sizeof *n);
  if (!n) abort();
  n->left = depth ? build(depth - 1) : NULL;
  n->right = depth ? build(depth - 1) : NULL;
  return n;
}

static uint64_t count(const Node *n) {
  return 1 + (n->left ? count(n->left) : 0) + (n->right ? count(n->right) : 0);
}

static void destroy(Node *n) {
  if (n->left) destroy(n->left);
  if (n->right) destroy(n->right);
  free(n);
}

static uint64_t count_and_free(Node *n) {
  uint64_t c = count(n);
  destroy(n);
  return c;
}

int main(void) {
  uint64_t total = count_and_free(build(MAX_DEPTH + 1));
  Node *long_lived = build(MAX_DEPTH);
  for (unsigned depth = MIN_DEPTH; depth <= MAX_DEPTH; depth += 2) {
    uint32_t iterations = 1u << (MAX_DEPTH - depth + MIN_DEPTH);
    for (uint32_t i = 0; i < iterations; i++) total += count_and_free(build(depth));
  }
  total += count_and_free(long_lived);
  printf("%llu\n", (unsigned long long)total);
  return 0;
}
