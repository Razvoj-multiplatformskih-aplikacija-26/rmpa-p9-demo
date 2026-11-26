class Timing {
  const Timing(this.perCallMicros);

  final List<double> perCallMicros;

  double get median {
    final sorted = [...perCallMicros]..sort();
    final middle = sorted.length ~/ 2;
    return sorted.length.isOdd ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2;
  }

  double get min => perCallMicros.reduce((a, b) => a < b ? a : b);

  double get max => perCallMicros.reduce((a, b) => a > b ? a : b);

  String describe(String label) =>
      '$label: medijana ${median.toStringAsFixed(2)} µs po pozivu '
      '(raspon ${min.toStringAsFixed(2)}–${max.toStringAsFixed(2)} µs, '
      '${perCallMicros.length} serija)';
}

const rounds = 30;
const callsPerRound = 200;
const warmupCalls = 500;

Future<Timing> measureAsync(Future<Object?> Function() call) async {
  for (var i = 0; i < warmupCalls; i++) {
    await call();
  }
  final perCall = <double>[];
  for (var round = 0; round < rounds; round++) {
    final watch = Stopwatch()..start();
    for (var i = 0; i < callsPerRound; i++) {
      await call();
    }
    watch.stop();
    perCall.add(watch.elapsedMicroseconds / callsPerRound);
  }
  return Timing(perCall);
}

Timing measureSync(Object? Function() call) {
  for (var i = 0; i < warmupCalls; i++) {
    call();
  }
  final perCall = <double>[];
  for (var round = 0; round < rounds; round++) {
    final watch = Stopwatch()..start();
    for (var i = 0; i < callsPerRound; i++) {
      call();
    }
    watch.stop();
    perCall.add(watch.elapsedMicroseconds / callsPerRound);
  }
  return Timing(perCall);
}
