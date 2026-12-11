import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/core/utils/validators.dart';

void main() {
  group('Validators.fullName', () {
    test('menolak kosong dan terlalu pendek', () {
      expect(Validators.fullName(null), 'Nama lengkap wajib diisi');
      expect(Validators.fullName('   '), 'Nama lengkap wajib diisi');
      expect(Validators.fullName('Al'), 'Nama minimal 3 karakter');
    });

    test('menerima nama yang valid', () {
      expect(Validators.fullName('Budi Santoso'), isNull);
    });
  });

  group('Validators.email', () {
    test('menolak kosong', () {
      expect(Validators.email(''), 'Email wajib diisi');
      expect(Validators.email(null), 'Email wajib diisi');
    });

    test('menolak format tidak valid', () {
      expect(Validators.email('budi'), 'Format email tidak valid');
      expect(Validators.email('budi@'), 'Format email tidak valid');
      expect(Validators.email('budi@mail'), 'Format email tidak valid');
      expect(Validators.email('budi@mail.c'), 'Format email tidak valid');
    });

    test('menerima format valid dan mengabaikan spasi tepi', () {
      expect(Validators.email('budi@mail.com'), isNull);
      expect(Validators.email('  budi.s+krl@mail.co.id  '), isNull);
    });
  });

  group('Validators.passwordRequired', () {
    test('hanya memeriksa terisi', () {
      expect(Validators.passwordRequired(''), 'Kata sandi wajib diisi');
      expect(Validators.passwordRequired(null), 'Kata sandi wajib diisi');
      expect(Validators.passwordRequired('x'), isNull);
    });
  });

  group('Validators.newPassword', () {
    test('menolak kosong', () {
      expect(Validators.newPassword(''), 'Kata sandi wajib diisi');
    });

    test('menolak kurang dari 8 karakter', () {
      expect(Validators.newPassword('abc123'), 'Kata sandi minimal 8 karakter');
    });

    test('menolak tanpa huruf atau tanpa angka', () {
      const message = 'Kata sandi harus mengandung huruf dan angka';
      expect(Validators.newPassword('abcdefgh'), message);
      expect(Validators.newPassword('12345678'), message);
    });

    test('menerima kombinasi huruf dan angka', () {
      expect(Validators.newPassword('abcd1234'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('menolak kosong dan tidak cocok', () {
      expect(
        Validators.confirmPassword('', 'abcd1234'),
        'Konfirmasi kata sandi wajib diisi',
      );
      expect(
        Validators.confirmPassword('abcd9999', 'abcd1234'),
        'Konfirmasi kata sandi tidak cocok',
      );
    });

    test('menerima yang sama', () {
      expect(Validators.confirmPassword('abcd1234', 'abcd1234'), isNull);
    });
  });
}