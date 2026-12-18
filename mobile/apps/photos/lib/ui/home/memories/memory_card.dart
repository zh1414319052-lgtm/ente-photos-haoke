import "package:ente_components/theme/theme.dart";
import "package:flutter/material.dart";
import "package:photos/core/constants.dart";
import "package:photos/models/memories/smart_memory.dart";
import "package:photos/ui/home/memories/memory_card_constants.dart";
import "package:photos/ui/home/memories/memory_cover_util.dart";
import "package:photos/ui/viewer/file/thumbnail_widget.dart";

/// Style D (Tactile Film & Copper) contact-sheet framed memory card:
/// clean photo inside top frame, solid metal-label footer with zero text overlay.
class MemoryCardWidget extends StatelessWidget {
  final SmartMemory memory;
  final VoidCallback onTap;
  final double width;
  final double height;

  const MemoryCardWidget({
    required this.memory,
    required this.width,
    required this.height,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (memory.memories.isEmpty) {
      return const SizedBox.shrink();
    }
    final itemIndex = getNextMemoryIndex(memory.memories);
    final item = memory.memories[itemIndex];
    final isSeen = item.isSeen();
    final colors = context.componentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF201C18) : colors.fillLight;
    final borderColor = isDark ? const Color(0xFF3B342C) : colors.strokeDark;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kMemoryCardStripGap / 2.0,
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(kMemoryCardBorderRadius),
            border: Border.all(color: borderColor, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(5, 5, 5, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Container(
                      foregroundDecoration: isSeen
                          ? const BoxDecoration(
                              color: Color(0xFFBFBFBF),
                              backgroundBlendMode: BlendMode.saturation,
                            )
                          : null,
                      child: Hero(
                        tag: "memories" + item.file.tag,
                        child: ThumbnailWidget(
                          item.file,
                          shouldShowSyncStatus: false,
                          thumbnailSize: thumbnailLargeSize,
                          key: Key("memories" + item.file.tag),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    if (!isSeen) ...[
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Hero(
                        tag: memory.title,
                        child: Material(
                          type: MaterialType.transparency,
                          child: Text(
                            memory.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.2,
                              color: isSeen ? colors.textLight : colors.textBase,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
