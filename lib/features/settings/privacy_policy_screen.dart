import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/localization/app_strings.dart';
import '../../app/theme/app_tokens.dart';
import '../common/mozakra_widgets.dart';

/// Dedicated in-app Privacy Policy screen reflecting `PrivacyInfo.xcprivacy` and App Store nutrition labels.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);
    final sections = strings.privacySections;

    return Scaffold(
      appBar: AppBar(title: Text(strings.privacyPolicyScreenTitle)),
      body: SafeArea(
        child: ReadableScaffoldBody(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpace.x4,
              AppSpace.x3,
              AppSpace.x4,
              AppSpace.x8,
            ),
            children: [
              // Zero-collection highlight summary
              PaperCard(
                backgroundColor: tokens.raised,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: tokens.positive.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(AppRadius.control),
                          ),
                          child: Icon(
                            LucideIcons.shieldCheck,
                            size: 20,
                            color: tokens.positive,
                          ),
                        ),
                        const SizedBox(width: AppSpace.x3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.appName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpace.x1),
                              Text(
                                strings.privacySummaryBadge,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: tokens.positive,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.x3),
                    Text(
                      strings.privacyBody,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: tokens.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.x4),

              // Structured policy sections
              for (var i = 0; i < sections.length; i++) ...[
                PaperCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sections[i].title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: AppSpace.x2),
                      Text(
                        sections[i].body,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: tokens.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                if (i < sections.length - 1) const SizedBox(height: AppSpace.x3),
              ],

              const SizedBox(height: AppSpace.x5),
              Text(
                strings.privacyPolicyUpdated,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tokens.textMuted,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

