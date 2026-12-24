import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A form-level (non-field) error; screen readers announce it when it appears.
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.errorSurface,
        border: Border.all(color: AppTokens.errorBorder),
        borderRadius: BorderRadius.circular(AppTokens.radiusSmall),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppTokens.errorText,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: AppTokens.errorText),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
