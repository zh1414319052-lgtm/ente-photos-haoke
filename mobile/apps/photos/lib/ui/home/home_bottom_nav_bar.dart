import 'dart:async';

import 'package:ente_components/theme/theme.dart';
import 'package:ente_strings/ente_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photos/core/event_bus.dart';
import 'package:photos/events/tab_changed_event.dart';
import 'package:photos/models/home_tab.dart';
import "package:photos/models/selected_albums.dart";
import 'package:photos/models/selected_files.dart';

const double homeBottomNavigationBarHeight = 78;

/// Style D (Tactile Film & Copper) machined-metal dock seated inside a full-width
/// opaque apron that cleanly covers the system gesture/navigation bar area so
/// scrolling media and labels never leak below or beside the dock.
class HomeBottomNavigationBar extends StatefulWidget {
  const HomeBottomNavigationBar(
    this.selectedFiles,
    this.selectedAlbums, {
    required this.selectedTabIndex,
    required this.showFeed,
    super.key,
  });

  final SelectedFiles selectedFiles;
  final SelectedAlbums selectedAlbums;
  final int selectedTabIndex;
  final bool showFeed;

  @override
  State<HomeBottomNavigationBar> createState() =>
      _HomeBottomNavigationBarState();
}

class _HomeBottomNavigationBarState extends State<HomeBottomNavigationBar> {
  static const Duration _doubleTapWindow = Duration(milliseconds: 350);
  late StreamSubscription<TabChangedEvent> _tabChangedEventSubscription;
  int currentTabIndex = 0;
  int? _lastTapIndex;
  DateTime? _lastTapAt;

  @override
  void initState() {
    super.initState();
    currentTabIndex = widget.selectedTabIndex;
    widget.selectedFiles.addListener(_selectedFilesListener);
    widget.selectedAlbums.addListener(_selectedAlbumsListener);
    _tabChangedEventSubscription = Bus.instance.on<TabChangedEvent>().listen((
      event,
    ) {
      if (event.source != TabChangedEventSource.tabBar) {
        if (mounted) {
          setState(() {
            currentTabIndex = event.selectedIndex;
          });
        }
      } else if (event.source == TabChangedEventSource.tabBar &&
          currentTabIndex == event.selectedIndex) {
        Bus.instance.fire(TabDoubleTapEvent(currentTabIndex));
      }
    });
  }

  @override
  void dispose() {
    _tabChangedEventSubscription.cancel();
    widget.selectedFiles.removeListener(_selectedFilesListener);
    widget.selectedAlbums.removeListener(_selectedAlbumsListener);
    super.dispose();
  }

  void _selectedFilesListener() {
    if (mounted) setState(() {});
  }

  void _selectedAlbumsListener() {
    if (mounted) setState(() {});
  }

  void _onTabChange(int index, {String mode = 'tabChanged'}) {
    if (mode == "OnPressed") {
      _handleSearchTabDoubleTap(index);
    }
    Bus.instance.fire(TabChangedEvent(index, TabChangedEventSource.tabBar));
  }

  void _handleSearchTabDoubleTap(int index) {
    final now = DateTime.now();
    final isRepeatTap =
        _lastTapIndex == index &&
        _lastTapAt != null &&
        now.difference(_lastTapAt!) <= _doubleTapWindow;
    _lastTapIndex = index;
    _lastTapAt = now;
    if (index != searchTabIndex || !isRepeatTap) return;
    if (currentTabIndex != searchTabIndex) {
      Bus.instance.fire(TabDoubleTapEvent(index));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hidden =
        widget.selectedFiles.files.isNotEmpty ||
        widget.selectedAlbums.albums.isNotEmpty;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final media = MediaQuery.of(context);
    final bottomInset = media.padding.bottom > media.viewPadding.bottom
        ? media.padding.bottom
        : media.viewPadding.bottom;
    final colors = context.componentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final apronBg = isDark ? const Color(0xFF171411) : const Color(0xFFF5F1EA);
    const double topPad = 8;
    const double bottomPad = 8;
    const double dockHeight = 62;
    final double totalHeight = hidden
        ? 0
        : (topPad + dockHeight + bottomPad + bottomInset);

    return RepaintBoundary(
      child: AnimatedContainer(
        duration: reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 260),
        curve: Curves.easeInOutCubic,
        width: double.infinity,
        height: totalHeight,
        decoration: BoxDecoration(
          color: apronBg,
          border: hidden
              ? null
              : Border(top: BorderSide(color: colors.strokeFaint, width: 1)),
        ),
        child: IgnorePointer(
          ignoring: hidden,
          child: ClipRect(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    14,
                    topPad,
                    14,
                    bottomPad + bottomInset,
                  ),
                  child: Center(
                    child: _MachinedDockBar(
                      selectedIndex: currentTabIndex,
                      showFeed: widget.showFeed,
                      reducedMotion: reducedMotion,
                      onTabChange: (index) =>
                          _onTabChange(index, mode: "OnPressed"),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MachinedDockBar extends StatelessWidget {
  const _MachinedDockBar({
    required this.selectedIndex,
    required this.showFeed,
    required this.reducedMotion,
    required this.onTabChange,
  });

  static const _tabs = [
    _HomeNavTab(
      semanticIdentifier: 'ente.photos.tab.home',
      outlineAsset: 'assets/icons/nav_bar/home_outline.svg',
      filledAsset: 'assets/icons/nav_bar/home_filled.svg',
    ),
    _HomeNavTab(
      semanticIdentifier: 'ente.photos.tab.albums',
      outlineAsset: 'assets/icons/nav_bar/albums_outline.svg',
      filledAsset: 'assets/icons/nav_bar/albums_filled.svg',
    ),
    _HomeNavTab(
      semanticIdentifier: 'ente.photos.tab.feed',
      outlineAsset: 'assets/icons/nav_bar/feed_outline.svg',
      filledAsset: 'assets/icons/nav_bar/feed_filled.svg',
    ),
    _HomeNavTab(
      semanticIdentifier: 'ente.photos.tab.search',
      outlineAsset: 'assets/icons/nav_bar/search_outline.svg',
      filledAsset: 'assets/icons/nav_bar/search_filled.svg',
    ),
  ];

  final int selectedIndex;
  final bool showFeed;
  final bool reducedMotion;
  final ValueChanged<int> onTabChange;

  String _labelForTab(StringsLocalizations l10n, int tabIndex) {
    return switch (tabIndex) {
      0 => l10n.photos,
      1 => l10n.albums,
      2 => l10n.feed,
      _ => l10n.search,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.componentColors;
    final l10n = context.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tabIndices = homeTabIndices(showFeed: showFeed);

    final topColor = isDark
        ? const Color(0xFF26221D)
        : const Color(0xFFFBF9F5);
    final bottomColor = isDark
        ? const Color(0xFF1E1A16)
        : const Color(0xFFF0E9DE);
    final outerBorder = isDark ? const Color(0xFF38312A) : colors.strokeDark;
    final topBevel = isDark ? const Color(0xFF4A4138) : const Color(0xFFFFFFFF);
    final slotBg = isDark ? const Color(0xFF171411) : colors.fillDark;
    final slotBorder = isDark ? const Color(0xFF4A4138) : colors.strokeDark;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.08),
              offset: const Offset(0, 4),
              blurRadius: 12,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            height: 62,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [topColor, bottomColor],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: outerBorder, width: 1),
            ),
            child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 12,
                    right: 12,
                    height: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            topBevel.withValues(alpha: 0.0),
                            topBevel,
                            topBevel.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 5,
                    ),
                    child: Row(
                children: List.generate(tabIndices.length, (i) {
                  final tabIndex = tabIndices[i];
                  final tab = _tabs[tabIndex];
                  final label = _labelForTab(l10n, tabIndex);
                  final isSelected = selectedIndex == tabIndex;
                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label: label,
                      identifier: tab.semanticIdentifier,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTabChange(tabIndex),
                        child: AnimatedContainer(
                          duration: reducedMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? slotBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? slotBorder
                                  : Colors.transparent,
                              width: 1,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox.square(
                                    dimension: 20,
                                    child: SvgPicture.asset(
                                      isSelected
                                          ? tab.filledAsset
                                          : tab.outlineAsset,
                                      colorFilter: ColorFilter.mode(
                                        isSelected
                                            ? colors.primary
                                            : colors.textLight,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  ExcludeSemantics(
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        height: 1.1,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? colors.textBase
                                            : colors.textLight,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                bottom: 1.5,
                                child: AnimatedContainer(
                                  duration: reducedMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 180),
                                  curve: Curves.easeOutCubic,
                                  width: isSelected ? 30 : 0,
                                  height: 2.5,
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius: BorderRadius.circular(1.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                    ),
                  ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}

class _HomeNavTab {
  const _HomeNavTab({
    required this.semanticIdentifier,
    required this.outlineAsset,
    required this.filledAsset,
  });

  final String semanticIdentifier;
  final String outlineAsset;
  final String filledAsset;
}
