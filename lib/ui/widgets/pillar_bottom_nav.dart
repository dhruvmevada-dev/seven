import 'package:material_ui/material_ui.dart';

import '../../models/pillar.dart';

class PillarBottomNav extends StatelessWidget {
  const PillarBottomNav({
    super.key,
    required this.selectedPillar,
    required this.onSelect,
  });

  final PillarType selectedPillar;
  final ValueChanged<PillarType> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101016),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: sevenPillars.map((pillar) {
              final isSelected = pillar.type == selectedPillar;
              return Expanded(
                child: Tooltip(
                  message: pillar.title,
                  child: InkWell(
                    onTap: () => onSelect(pillar.type),
                    splashColor: pillar.accentColor.withValues(alpha: 0.15),
                    highlightColor: Colors.transparent,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isSelected ? 18 : 0,
                          height: 2.5,
                          margin: const EdgeInsets.only(bottom: 5),
                          decoration: BoxDecoration(
                            color: pillar.accentColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? pillar.accentColor.withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            pillar.icon,
                            size: 21,
                            color: isSelected
                                ? pillar.accentColor
                                : pillar.accentColor.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
