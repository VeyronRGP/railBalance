import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';

/// Baris tautan di bawah form, misalnya "Belum punya akun? Daftar".
///
/// Memakai [Wrap] agar teks turun ke baris berikutnya di layar sempit atau
/// saat ukuran font sistem diperbesar, tanpa overflow.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.actionLabel,
    required this.onPressed,
  });

  final String question;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        TextButton(onPressed: onPressed, child: Text(actionLabel)),
      ],
    );
  }
}