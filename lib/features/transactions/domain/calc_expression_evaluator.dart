import 'package:coinpath/core/utils/money.dart';

/// Evaluates simple arithmetic typed into the amount field ("12 + 5 x 2",
/// "(100 - 25.5) / 3", "1.250,50 + 10").
///
/// Strict recursive-descent parser: anything it does not fully understand
/// yields `null` rather than a silently-wrong number. (The previous
/// implementation dropped unknown characters, so "12a+3" became 15 and
/// "2(3)" became 3.)
///
/// Grammar:
///   expr   := term (('+' | '-') term)*
///   term   := factor (('*' | '/') factor)*
///   factor := ('+' | '-') factor | '(' expr ')' | number
class CalcExpressionEvaluator {
  CalcExpressionEvaluator._();

  static const int _maxDepth = 64;

  /// Returns the value, or `null` if the expression is empty, malformed,
  /// divides by zero, or is not finite.
  static double? evaluate(String expression) {
    final src = expression
        .replaceAll('\u00D7', '*')
        .replaceAll('\u00F7', '/')
        .replaceAll('\u2212', '-')
        .replaceAll('x', '*')
        .replaceAll('X', '*')
        .replaceAll(RegExp(r'[\s\u00A0]'), '');
    if (src.isEmpty) return null;

    final parser = _Parser(src);
    final value = parser.parse();
    if (value == null || !value.isFinite) return null;
    // Strip binary noise: 0.1 + 0.2 -> 0.3
    return double.parse(value.toStringAsFixed(10));
  }
}

class _Parser {
  _Parser(this._s);

  final String _s;
  int _i = 0;
  int _depth = 0;
  bool _failed = false;

  double? parse() {
    final v = _expr();
    if (_failed || v == null || _i != _s.length) return null;
    return v;
  }

  bool get _atEnd => _i >= _s.length;
  String get _cur => _s[_i];

  double? _expr() {
    var left = _term();
    while (!_failed && !_atEnd && (_cur == '+' || _cur == '-')) {
      final op = _cur;
      _i++;
      final right = _term();
      if (right == null) return _fail();
      left = op == '+' ? left! + right : left! - right;
    }
    return left;
  }

  double? _term() {
    var left = _factor();
    while (!_failed && !_atEnd && (_cur == '*' || _cur == '/')) {
      final op = _cur;
      _i++;
      final right = _factor();
      if (right == null) return _fail();
      if (op == '/') {
        if (right == 0) return _fail();
        left = left! / right;
      } else {
        left = left! * right;
      }
    }
    return left;
  }

  double? _factor() {
    if (_failed || _atEnd) return _fail();
    if (_cur == '-') {
      _i++;
      final v = _factor();
      return v == null ? _fail() : -v;
    }
    if (_cur == '+') {
      _i++;
      final v = _factor();
      return v ?? _fail();
    }
    if (_cur == '(') {
      if (++_depth > CalcExpressionEvaluator._maxDepth) return _fail();
      _i++;
      final v = _expr();
      if (v == null || _atEnd || _cur != ')') return _fail();
      _i++;
      _depth--;
      return v;
    }
    return _number();
  }

  double? _number() {
    final start = _i;
    while (!_atEnd && RegExp(r'[0-9.,]').hasMatch(_cur)) {
      _i++;
    }
    if (_i == start) return _fail();
    final v = Money.parseUnsigned(_s.substring(start, _i));
    return v ?? _fail();
  }

  double? _fail() {
    _failed = true;
    return null;
  }
}
