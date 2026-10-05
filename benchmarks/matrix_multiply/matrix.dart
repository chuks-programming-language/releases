void main() {
  const int N = 200;
  final A = List<int>.filled(N * N, 0);
  final B = List<int>.filled(N * N, 0);
  final C = List<int>.filled(N * N, 0);
  for (int i = 0; i < N * N; i++) {
    A[i] = i % 100;
    B[i] = (i * 3 + 7) % 100;
  }
  for (int i = 0; i < N; i++) {
    for (int j = 0; j < N; j++) {
      int sum = 0;
      for (int k = 0; k < N; k++) {
        sum += A[i * N + k] * B[k * N + j];
      }
      C[i * N + j] = sum;
    }
  }
  int checksum = 0;
  for (int i = 0; i < N; i++) {
    checksum += C[i * N + i];
  }
  print(checksum);
}
