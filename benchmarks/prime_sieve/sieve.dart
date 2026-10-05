void main() {
  const int N = 1000000;
  final sieve = List<bool>.filled(N, true);
  sieve[0] = false;
  sieve[1] = false;
  for (int i = 2; i * i < N; i++) {
    if (sieve[i]) {
      for (int j = i * i; j < N; j += i) {
        sieve[j] = false;
      }
    }
  }
  int count = 0;
  for (int i = 0; i < N; i++) {
    if (sieve[i]) count++;
  }
  print(count);
}
