/// Holds ONE of two values.
/// Same convention as your old project:
///   left  = success
///   right = error
class Either<L, R> {
  final L? _left;
  final R? _right;

  bool get isLeft => _left != null;
  bool get isRight => _right != null;

  Either.left(this._left) : _right = null;
  Either.right(this._right) : _left = null;

  L getLeft() {
    if (_left == null) throw Exception('No left value present');
    return _left;
  }

  R getRight() {
    if (_right == null) throw Exception('No right value present');
    return _right;
  }

  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return isLeft ? onLeft(getLeft()) : onRight(getRight());
  }
}
