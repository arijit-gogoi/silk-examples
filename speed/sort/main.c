// Sorts COUNT pseudo-random u32 values with each language's standard stable sort: Silk
// List.sort, C qsort (not stable; the only sort in the C library) and Rust slice::sort.
// Prints a hash of the sorted values, so every language must produce the same order.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define COUNT 3000000

static int compare(const void *a, const void *b) {
  uint32_t x = *(const uint32_t *)a, y = *(const uint32_t *)b;
  return (x > y) - (x < y);
}

int main(void) {
  uint32_t *values = malloc(COUNT * sizeof *values);
  if (!values) return 1;
  uint32_t x = 1;
  for (size_t i = 0; i < COUNT; i++) { x = x * 1664525u + 1013904223u; values[i] = x; }
  qsort(values, COUNT, sizeof *values, compare);
  uint64_t hash = 0;
  for (size_t i = 0; i < COUNT; i++) hash = hash * 31 + values[i];
  printf("%llu\n", (unsigned long long)hash);
  free(values);
  return 0;
}
