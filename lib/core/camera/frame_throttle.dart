/// Live detection on the camera stream (brief §4.2 #4): at most [perSecond]
/// frames a second, and frames that arrive while one is being processed
/// are dropped, never queued.
class FrameThrottle {
  FrameThrottle({this.perSecond = 3, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final int perSecond;
  final DateTime Function() _clock;
  bool _busy = false;
  DateTime? _last;

  bool get busy => _busy;

  /// True when this frame should be processed; call [done] when finished.
  bool take() {
    if (_busy) return false;
    final now = _clock();
    final gap = Duration(microseconds: 1000000 ~/ perSecond);
    if (_last != null && now.difference(_last!) < gap) return false;
    _last = now;
    _busy = true;
    return true;
  }

  void done() => _busy = false;

  /// Runs [work] for this frame unless it is dropped.
  Future<void> run(Future<void> Function() work) async {
    if (!take()) return;
    try {
      await work();
    } finally {
      done();
    }
  }
}
