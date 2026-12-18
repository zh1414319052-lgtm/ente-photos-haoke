import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// Pure-Dart RFC 8032 Ed25519 signature verifier.
/// Works consistently on Android API 24–36 and desktop/test Dart VMs without
/// native FFI or platform crypto version limitations.
class Ed25519Verifier {
  const Ed25519Verifier._();

  // p = 2^255 - 19
  static final BigInt _p = (BigInt.one << 255) - BigInt.from(19);

  // l = 2^252 + 27742317777372353535851937790883648493
  static final BigInt _l =
      (BigInt.one << 252) +
      BigInt.parse('27742317777372353535851937790883648493');

  // d = -121665 / 121666 mod p
  static final BigInt _d =
      (BigInt.from(-121665) * _modInverse(BigInt.from(121666))) % _p;

  // sqrt(-1) mod p = 2^((p-1)/4) mod p
  static final BigInt _i = BigInt.two.modPow((_p - BigInt.one) >> 2, _p);

  // Base point B = (Bx, By)
  static final _ExtPoint _basePoint = _buildBasePoint();

  static _ExtPoint _buildBasePoint() {
    final by = (BigInt.from(4) * _modInverse(BigInt.from(5))) % _p;
    final bx = _recoverX(by, 0);
    if (bx == null) {
      throw StateError('Failed to recover Ed25519 base point');
    }
    return _ExtPoint(bx, by, BigInt.one, (bx * by) % _p);
  }

  static BigInt _mod(BigInt a) {
    final r = a % _p;
    return r.isNegative ? r + _p : r;
  }

  static BigInt _modInverse(BigInt a) {
    return _mod(a).modPow(_p - BigInt.two, _p);
  }

  static BigInt _decodeLittleEndian(Uint8List bytes, int start, int length) {
    var result = BigInt.zero;
    for (var i = length - 1; i >= 0; i--) {
      result = (result << 8) | BigInt.from(bytes[start + i]);
    }
    return result;
  }

  static BigInt? _recoverX(BigInt y, int sign) {
    if (y >= _p) return null;
    final y2 = _mod(y * y);
    final u = _mod(y2 - BigInt.one);
    final v = _mod(_d * y2 + BigInt.one);
    final v3 = _mod(v * v * v);
    final v7 = _mod(v3 * v3 * v);
    var x = _mod(u * v3 * (_mod(u * v7).modPow((_p - BigInt.from(5)) >> 3, _p)));

    final vx2 = _mod(v * x * x);
    if (vx2 == _mod(-u)) {
      x = _mod(x * _i);
    } else if (vx2 != u) {
      return null;
    }

    if (x == BigInt.zero && sign == 1) return null;
    if ((x.isOdd ? 1 : 0) != sign) {
      x = _mod(_p - x);
    }
    return x;
  }

  static _ExtPoint? _decodePoint(Uint8List encoded) {
    if (encoded.length != 32) return null;
    final copy = Uint8List.fromList(encoded);
    final sign = (copy[31] >> 7) & 1;
    copy[31] &= 0x7F;
    final y = _decodeLittleEndian(copy, 0, 32);
    final x = _recoverX(y, sign);
    if (x == null) return null;
    return _ExtPoint(x, y, BigInt.one, _mod(x * y));
  }

  static _ExtPoint _pointAdd(_ExtPoint p1, _ExtPoint p2) {
    final a = _mod((p1.y - p1.x) * (p2.y - p2.x));
    final b = _mod((p1.y + p1.x) * (p2.y + p2.x));
    final c = _mod(BigInt.two * _d * p1.t * p2.t);
    final d = _mod(BigInt.two * p1.z * p2.z);
    final e = _mod(b - a);
    final f = _mod(d - c);
    final g = _mod(d + c);
    final h = _mod(b + a);
    return _ExtPoint(_mod(e * f), _mod(g * h), _mod(f * g), _mod(e * h));
  }

  static _ExtPoint _scalarMult(_ExtPoint p, BigInt scalar) {
    var result = _ExtPoint.identity;
    var addend = p;
    var k = scalar;
    while (k > BigInt.zero) {
      if (k.isOdd) {
        result = _pointAdd(result, addend);
      }
      addend = _pointAdd(addend, addend);
      k >>= 1;
    }
    return result;
  }

  static bool _pointEqual(_ExtPoint p1, _ExtPoint p2) {
    return _mod(p1.x * p2.z) == _mod(p2.x * p1.z) &&
        _mod(p1.y * p2.z) == _mod(p2.y * p1.z);
  }

  /// Verifies an RFC 8032 Ed25519 [signature] (64 bytes) over exact [message]
  /// bytes using a raw 32-byte [publicKey].
  static bool verify({
    required Uint8List message,
    required Uint8List signature,
    required Uint8List publicKey,
  }) {
    if (signature.length != 64 || publicKey.length != 32) {
      return false;
    }
    final rBytes = Uint8List.sublistView(signature, 0, 32);
    final sBytes = Uint8List.sublistView(signature, 32, 64);

    final s = _decodeLittleEndian(sBytes, 0, 32);
    if (s >= _l) {
      return false;
    }

    final aPoint = _decodePoint(publicKey);
    final rPoint = _decodePoint(rBytes);
    if (aPoint == null || rPoint == null) {
      return false;
    }

    // k = SHA-512(R || A || M) mod l
    final hashInput = Uint8List(64 + message.length)
      ..setRange(0, 32, rBytes)
      ..setRange(32, 64, publicKey)
      ..setRange(64, 64 + message.length, message);
    final digest = Uint8List.fromList(sha512.convert(hashInput).bytes);
    final k = _decodeLittleEndian(digest, 0, 64) % _l;

    // Check [S]B == R + [k]A (standard RFC 8032 check)
    final lhs = _scalarMult(_basePoint, s);
    final rhs = _pointAdd(rPoint, _scalarMult(aPoint, k));
    return _pointEqual(lhs, rhs);
  }
}

class _ExtPoint {
  final BigInt x;
  final BigInt y;
  final BigInt z;
  final BigInt t;

  const _ExtPoint(this.x, this.y, this.z, this.t);

  static final _ExtPoint identity = _ExtPoint(
    BigInt.zero,
    BigInt.one,
    BigInt.one,
    BigInt.zero,
  );
}
