import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// App Store & Google Play Çocuk Politikası gereği gerçek para ile
/// satın alma öncesi gösterilen Ebeveyn Kilidi (Parental Gate) diyaloğu.
Future<bool> showParentalGateDialog(BuildContext context,
    {required String itemTitle, required String priceLabel}) async {
  final rng = math.Random();
  final a = 4 + rng.nextInt(6); // 4..9
  final b = 3 + rng.nextInt(6); // 3..8
  final correctAnswer = a * b;

  final options = <int>{correctAnswer};
  while (options.length < 4) {
    final wrong = correctAnswer + (rng.nextInt(9) - 4);
    if (wrong > 5 && wrong != correctAnswer) {
      options.add(wrong);
    }
  }
  final shuffled = options.toList()..shuffle(rng);

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      String? errorText;
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: AppTheme.clinicCream,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
              side: const BorderSide(color: AppTheme.berryPurple, width: 3),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.berryPurple.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_rounded,
                      color: AppTheme.berryPurple),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Ebeveyn Onayı',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$itemTitle ($priceLabel) satın alma işlemine devam etmek için lütfen soruyu çözün:',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13.5),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: AppTheme.berryPurple.withValues(alpha: 0.35),
                        width: 2),
                  ),
                  child: Text(
                    '$a × $b = ?',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.deepInk,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: shuffled.map((opt) {
                    return JuicyButton(
                      color: AppTheme.berryPurple,
                      shadowColor: const Color(0xFF6332CC),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      borderRadius: 16,
                      onTap: () {
                        if (opt == correctAnswer) {
                          Navigator.of(ctx).pop(true);
                        } else {
                          setState(() =>
                              errorText = 'Yanlış cevap, tekrar deneyin.');
                        }
                      },
                      child: Text(
                        '$opt',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorText!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Vazgeç',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          );
        },
      );
    },
  );

  return result ?? false;
}
