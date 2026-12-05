// Hash map of u64 keys: COUNT inserts into a map that starts empty and grows, then 2 * COUNT
// lookups, half hits and half misses. All three languages use the same splitmix64 hash
// (Silk's Hash.mix), so this compares the table code, not the hash. Prints the sum of the values
// found and the map length. C has no standard hash map: this is open addressing with linear
// probing, 8 buckets at first, doubled before more than 3/4 are full (the same policy as Silk).
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define COUNT 1000000ull

typedef struct { uint64_t key, value; } Entry;
typedef struct { Entry *entries; uint8_t *used; size_t buckets, length; } Map;

static uint64_t mix(uint64_t seed, uint64_t v) {
  uint64_t z = v + seed + 11400714819323198485ull;
  z = (z ^ (z >> 30)) * 13787848793156543929ull;
  z = (z ^ (z >> 27)) * 10723151780598845931ull;
  return z ^ (z >> 31);
}

static uint64_t next(uint64_t x) { return x * 6364136223846793005ull + 1442695040888963407ull; }

static void place(Map *m, uint64_t key, uint64_t value) {
  size_t i = mix(17, key) & (m->buckets - 1);
  while (m->used[i]) {
    if (m->entries[i].key == key) { m->entries[i].value = value; return; }
    i = (i + 1) & (m->buckets - 1);
  }
  m->used[i] = 1;
  m->entries[i] = (Entry){key, value};
  m->length++;
}

static void grow(Map *m) {
  Map old = *m;
  m->buckets = old.buckets ? old.buckets * 2 : 8;
  m->entries = malloc(m->buckets * sizeof(Entry));
  m->used = calloc(m->buckets, 1);
  if (!m->entries || !m->used) abort();
  m->length = 0;
  for (size_t i = 0; i < old.buckets; i++)
    if (old.used[i]) place(m, old.entries[i].key, old.entries[i].value);
  free(old.entries);
  free(old.used);
}

static void insert(Map *m, uint64_t key, uint64_t value) {
  if ((m->length + 1) * 4 > m->buckets * 3) grow(m);
  place(m, key, value);
}

static uint64_t get(const Map *m, uint64_t key) {
  size_t i = mix(17, key) & (m->buckets - 1);
  while (m->used[i]) {
    if (m->entries[i].key == key) return m->entries[i].value;
    i = (i + 1) & (m->buckets - 1);
  }
  return 0;
}

int main(void) {
  Map m = {0};
  uint64_t x = 1;
  for (uint64_t i = 0; i < COUNT; i++) { x = next(x); insert(&m, x >> 24, i); }
  uint64_t sum = 0;
  x = 1;
  for (uint64_t i = 0; i < 2 * COUNT; i++) { x = next(x); sum += get(&m, x >> 24); }
  printf("%llu %llu\n", (unsigned long long)sum, (unsigned long long)m.length);
  free(m.entries);
  free(m.used);
  return 0;
}
