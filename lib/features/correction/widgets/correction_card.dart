import 'package:flutter/material.dart';
import '../../../data/models/message_model.dart';
import '../../../core/theme/app_theme.dart';

/// Widget untuk menampilkan koreksi grammar/vocab dari AI
class CorrectionCard extends StatelessWidget {
  final CorrectionData correction;

  const CorrectionCard({super.key, required this.correction});

  @override
  Widget build(BuildContext context) {
    final color = _getColorForType(correction.type);

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                _getIconForType(correction.type),
                size: 16,
                color: color,
              ),
              const SizedBox(width: 6),
              Text(
                _getLabelForType(correction.type),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Before → After
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kurang tepat:',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                    Text(
                      correction.original,
                      style: TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: AppTheme.errorColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lebih baik:',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                    Text(
                      correction.corrected,
                      style: TextStyle(
                        color: AppTheme.successColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Explanation
          Text(
            correction.explanation,
            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'grammar':
        return Colors.orange;
      case 'vocabulary':
        return Colors.blue;
      case 'spelling':
        return Colors.purple;
      case 'punctuation':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'grammar':
        return Icons.spellcheck;
      case 'vocabulary':
        return Icons.menu_book;
      case 'spelling':
        return Icons.text_fields;
      case 'punctuation':
        return Icons.format_quote;
      default:
        return Icons.lightbulb_outline;
    }
  }

  String _getLabelForType(String type) {
    switch (type) {
      case 'grammar':
        return 'Koreksi Tata Bahasa';
      case 'vocabulary':
        return 'Koreksi Kosakata';
      case 'spelling':
        return 'Koreksi Ejaan';
      case 'punctuation':
        return 'Koreksi Tanda Baca';
      default:
        return 'Koreksi';
    }
  }
}
