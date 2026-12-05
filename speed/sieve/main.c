// Sieve of Eratosthenes over 50 million bytes: indexed loads and stores, so the cost of
// bounds checks shows here. Prints how many primes are below LIMIT.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define LIMIT 50000000

static uint64_t sieve(uint8_t *composite, size_t length) {
  uint64_t count = 0;
  for (size_t i = 2; i < length; i++) {
    if (composite[i] == 0) {
      count++;
      for (size_t j = i * i; j < length; j += i) composite[j] = 1;
    }
  }
  return count;
}

int main(void) {
  uint8_t *composite = calloc(LIMIT, 1);
  if (!composite) return 1;
  printf("%llu\n", (unsigned long long)sieve(composite, LIMIT));
  free(composite);
  return 0;
}
