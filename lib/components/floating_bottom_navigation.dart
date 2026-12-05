// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/glass_surface.dart';

const _itemHeight = 58.0;
const _motion = Duration(milliseconds: 320);
const _curve = Curves.easeOutCubic;

class FloatingBottomNavigation<T> extends StatelessWidget {
  const FloatingBottomNavigation({
    super.key,
    required this.selected,
    required this.destinations,
    required this.onSelected,
  });

  final T selected;
  final List<FloatingNavigationDestination<T>> destinations;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final index = destinations.indexWhere((item) => item.value == selected);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          shadows: [
            BoxShadow(
              color: AppColors.navpanelShadow,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        // Grey outline plus the white glass edge, drawn over the content.
        // Both fade out over the rounded ends.
        child: CustomPaint(
          foregroundPainter: GlassEdgePainter(
            const StadiumBorder(),
            outline: AppColors.navpanelOuterBorder,
            innerBorder: AppColors.navpanelInnerBorder,
            fadeOutlineEnds: true,
          ),
          child: ClipPath(
            clipper: const ShapeBorderClipper(shape: StadiumBorder()),
            child: BackdropFilter(
              filter: glassBackdropFilter(
                blur: AppColors.navpanelBlur,
                saturation: AppColors.navpanelSaturation,
              ),
              child: GlassFinish(
                shape: const StadiumBorder(),
                top: AppColors.navpanelBackgroundTop,
                bottom: AppColors.navpanelBackgroundBottom,
                glow: AppColors.navpanelInnerGlow,
                shade: AppColors.navpanelInnerShade,
                glowSize: AppColors.navpanelInnerGlowSize,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final count = destinations.length;
                      final width = constraints.maxWidth / count;
                      return SizedBox(
                        height: _itemHeight,
                        child: Stack(
                          children: [
                            // The glass highlight glides to the selected page.
                            // It fades out on pages without a tab (Settings).
                            AnimatedPositionedDirectional(
                              duration: _motion,
                              curve: _curve,
                              top: 0,
                              bottom: 0,
                              width: width,
                              start: (index < 0 ? 0 : index) * width,
                              child: AnimatedOpacity(
                                duration: _motion,
                                curve: _curve,
                                opacity: index < 0 ? 0 : 1,
                                child: GlassSurface(
                                  backgroundTop:
                                      AppColors.navpanelHighlightBackgroundTop,
                                  backgroundBottom: AppColors
                                      .navpanelHighlightBackgroundBottom,
                                  innerBorder:
                                      AppColors.navpanelHighlightInnerBorder,
                                  outerBorder:
                                      AppColors.navpanelHighlightOuterBorder,
                                  shadow: AppColors.navpanelHighlightShadow,
                                  child: SizedBox.expand(),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (var i = 0; i < count; i++)
                                  Expanded(
                                    child: _NavigationItem<T>(
                                      destination: destinations[i],
                                      selected: i == index,
                                      onTap: () =>
                                          onSelected(destinations[i].value),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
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

class FloatingNavigationDestination<T> {
  const FloatingNavigationDestination(
    this.value,
    this.label,
    this.icon, {
    this.id,
  });

  final T value;
  final String label;
  final IconData icon;
  final String? id;
}

class _NavigationItem<T> extends StatelessWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final FloatingNavigationDestination<T> destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    key: ValueKey(
      'bottom-nav-${destination.id ?? destination.label.toLowerCase()}',
    ),
    // Transparent: the sliding glass highlight shows the selected page.
    type: MaterialType.transparency,
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    // No ripple or pressed tint: the gliding glass is the click feedback, and
    // a grey flash before it arrived looked strange. Unselected tabs keep the
    // hover tint; the selected one never tints its glass.
    child: InkWell(
      // A new InkWell when selection changes: the old one would keep the
      // hover highlight it already drew while the cursor stays still.
      key: ValueKey(selected),
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      overlayColor: WidgetStateProperty.resolveWith(
        (states) =>
            !selected &&
                (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused))
            ? AppColors.navpanelItemHover
            : Colors.transparent,
      ),
      child: Semantics(
        selected: selected,
        button: true,
        child: SizedBox(
          height: _itemHeight,
          // Color and glow fade in together with the moving highlight.
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: selected ? 1 : 0),
            duration: _motion,
            curve: _curve,
            builder: (context, on, _) => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  destination.icon,
                  size: 22,
                  color: Color.lerp(
                    AppColors.navpanelIcon,
                    AppColors.navpanelIconSelected,
                    on,
                  ),
                  shadows: [
                    Shadow(
                      color: AppColors.faded(AppColors.navpanelIconGlow, on),
                      blurRadius: 10,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Color.lerp(
                          AppColors.navpanelLabel,
                          AppColors.navpanelLabelSelected,
                          on,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
