import "package:ente_components/hugeicons.dart";
import "package:ente_components/theme/theme.dart";
import 'package:flutter/material.dart';
import "package:photos/service_locator.dart";
import "package:photos/ui/common/backup_flow_helper.dart";

class HomeHeaderWidget extends StatefulWidget {
  final Widget centerWidget;
  const HomeHeaderWidget({required this.centerWidget, super.key});

  @override
  State<HomeHeaderWidget> createState() => _HomeHeaderWidgetState();
}

class _HomeHeaderWidgetState extends State<HomeHeaderWidget> {
  @override
  Widget build(BuildContext context) {
    final colors = context.componentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg = isDark ? const Color(0xFF1B1713) : colors.fillLight;
    final showAddAlbumAction =
        !isLocalGalleryMode || permissionService.hasGrantedLimitedPermissions();

    return Container(
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(bottom: BorderSide(color: colors.strokeFaint, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _MachinedHeaderButton(
            icon: HugeIcons.strokeRoundedMenu01,
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onTap: () => Scaffold.of(context).openDrawer(),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: widget.centerWidget,
            ),
          ),
          showAddAlbumAction
              ? _MachinedHeaderButton(
                  icon: HugeIcons.strokeRoundedUpload01,
                  onTap: () async => handleFullPermissionBackupFlow(context),
                )
              : const SizedBox(width: 48, height: 48),
        ],
      ),
    );
  }
}

class _MachinedHeaderButton extends StatelessWidget {
  const _MachinedHeaderButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final List<List<dynamic>> icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.componentColors;
    final btn = SizedBox(
      width: 48,
      height: 48,
      child: Center(
        child: Material(
          color: colors.fillLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: colors.strokeDark, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: HugeIcon(icon: icon, size: 20, color: colors.iconColor),
              ),
            ),
          ),
        ),
      ),
    );
    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}
