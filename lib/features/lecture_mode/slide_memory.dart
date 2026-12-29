/// Remembers the slide last chosen in each lecture, so lecture mode reopens
/// on it (S-8: the picker defaults to the last chosen slide).
///
/// Memory only, for this app session: nothing is written to the device or
/// sent anywhere. The app shares [session]; tests pass their own instance.
class SlideMemory {
  final Map<String, int> _slides = {};

  /// The app session's memory.
  static final SlideMemory session = SlideMemory();

  /// The slide last chosen in [lectureId], kept within 1…[slideCount];
  /// slide 1 when none was chosen yet.
  int slideFor(String lectureId, int slideCount) {
    final last = _slides[lectureId] ?? 1;
    return last.clamp(1, slideCount < 1 ? 1 : slideCount);
  }

  void remember(String lectureId, int slide) => _slides[lectureId] = slide;
}
