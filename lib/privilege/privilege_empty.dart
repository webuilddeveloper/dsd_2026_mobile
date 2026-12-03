import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/style_theme.dart';
import 'package:flutter/material.dart';

class PrivilegeEmpty extends StatelessWidget {
  const PrivilegeEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final language = AppStrings.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [Color(0xFFFFFBED), Color(0xFFF2F5E5)],
        ),
        border: Border.all(color: AppColors.primaryShade),
        borderRadius: BorderRadius.circular(20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth < 248 ||
              MediaQuery.textScalerOf(context).scale(16) > 20;
          final textAlign = stacked ? TextAlign.center : TextAlign.start;
          final imageSize =
              (constraints.maxWidth * 0.36).clamp(88.0, 136.0).toDouble();
          final illustration = Image.asset(
            'assets/DSD/imgs/privilege_coming_soon.webp',
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          );
          final copy = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F1D9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  language.privilegeComingSoon,
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF28563B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                language.privilegeComingSoonTitle,
                textAlign: textAlign,
                style: textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF263F32),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                language.privilegeComingSoonDescription,
                textAlign: textAlign,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textDark,
                  height: 1.5,
                ),
              ),
            ],
          );

          if (stacked) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [illustration, const SizedBox(height: 8), copy],
            );
          }

          return Row(
            children: [
              Expanded(child: copy),
              const SizedBox(width: 12),
              illustration,
            ],
          );
        },
      ),
    );
  }
}
