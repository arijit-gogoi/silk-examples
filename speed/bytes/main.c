// Counts one letter in a 16 MiB buffer of pseudo-random lowercase letters, PASSES times with a
// different letter each pass: a plain scalar loop over bytes, which the compiler vectorizes.
// Prints the total count.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define SIZE 16777216
#define PASSES 20

static uint64_t count_byte(const uint8_t *text, size_t length, uint8_t needle) {
  uint64_t count = 0;
  for (size_t i = 0; i < length; i++) count += text[i] == needle;
  return count;
}

int main(void) {
  uint8_t *text = malloc(SIZE);
  if (!text) return 1;
  uint32_t x = 7;
  for (size_t i = 0; i < SIZE; i++) { x = x * 1664525u + 1013904223u; text[i] = 97 + (x >> 24) % 26; }
  uint64_t total = 0;
  for (uint32_t pass = 0; pass < PASSES; pass++) total += count_byte(text, SIZE, 97 + pass % 26);
  printf("%llu\n", (unsigned long long)total);
  free(text);
  return 0;
}
