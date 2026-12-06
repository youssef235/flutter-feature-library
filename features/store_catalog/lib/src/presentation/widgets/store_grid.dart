/// The column count of a product or category grid on a page [width] wide.
/// Wide pages get more columns instead of two stretched cards.
int storeGridColumns(double width, {int max = 5}) =>
    (width >= 1200
            ? 5
            : width >= 900
            ? 4
            : width >= 620
            ? 3
            : 2)
        .clamp(2, max);

/// The tile ratio that keeps a card's shape as the columns change.
double storeGridRatio(int columns) => switch (columns) {
  2 => 0.78,
  3 => 0.86,
  4 => 0.92,
  _ => 1.0,
};
