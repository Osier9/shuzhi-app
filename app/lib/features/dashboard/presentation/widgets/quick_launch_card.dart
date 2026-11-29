import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../models/dashboard_view_data.dart';

/// S3 静态快捷入口；外部唤起在 S8 接入。
class QuickLaunchCard extends StatelessWidget {
  const QuickLaunchCard({
    super.key,
    required this.onEntryTap,
    required this.onAddSite,
  });

  final ValueChanged<QuickEntryData> onEntryTap;
  final VoidCallback onAddSite;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SectionHeader(
            icon: Icons.bolt_rounded,
            title: '快捷启动',
            tag: '入口 / 功能',
          ),
          for (final QuickGroupData group in DashboardDemo.quickGroups) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: 6),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.cyan,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(color: AppColors.glowCyan, blurRadius: 6),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    group.title,
                    style: AppTypography.caption.copyWith(
                      letterSpacing: 1.4,
                      color: AppColors.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                const double gap = 9;
                final double itemWidth =
                    (constraints.maxWidth - gap * 3) / 4;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: <Widget>[
                    for (final QuickEntryData entry in group.entries)
                      SizedBox(
                        width: itemWidth,
                        child: _QuickTile(
                          entry: entry,
                          onTap: () => onEntryTap(entry),
                        ),
                      ),
                    if (group == DashboardDemo.quickGroups.first)
                      SizedBox(
                        width: itemWidth,
                        child: _AddSiteTile(onTap: onAddSite),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.entry, required this.onTap});

  final QuickEntryData entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.input),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: entry.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  border: Border.all(
                    color: entry.color.withValues(alpha: 0.4),
                  ),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(color: AppColors.cardShadow, blurRadius: 8),
                  ],
                ),
                child: Icon(entry.icon, size: 18, color: entry.color),
              ),
              const SizedBox(height: 6),
              Text(
                entry.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(color: AppColors.inkDim),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddSiteTile extends StatelessWidget {
  const _AddSiteTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.input),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  border: Border.all(color: AppColors.lineStrong),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '添加',
                style: AppTypography.caption.copyWith(color: AppColors.inkDim),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
