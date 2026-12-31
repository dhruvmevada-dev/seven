import 'package:material_ui/material_ui.dart';

import '../../models/pillar.dart';

class PillarTabBar extends StatelessWidget {
  const PillarTabBar({
    super.key,
    required this.selectedPillar,
    required this.onSelect,
  });

  final PillarType selectedPillar;
  final ValueChanged<PillarType> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: sevenPillars.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final pillar = sevenPillars[index];
          final isSelected = pillar.type == selectedPillar;

          return GestureDetector(
            onTap: () => onSelect(pillar.type),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? pillar.accentColor.withValues(alpha: 0.14)
                    : const Color(0xFF13131A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? pillar.accentColor.withValues(alpha: 0.85)
                      : Colors.white.withValues(alpha: 0.06),
                  width: isSelected ? 1.3 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: pillar.accentColor.withValues(alpha: 0.22),
                          blurRadius: 12,
                          spreadRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    pillar.icon,
                    size: 18,
                    color: isSelected
                        ? pillar.accentColor
                        : pillar.accentColor.withValues(alpha: 0.55),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    pillar.title,
                    style: pillar.headingStyle(
                      size: 13,
                      color: isSelected
                          ? pillar.accentColor
                          : Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
