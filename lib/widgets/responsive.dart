import 'package:flutter/material.dart';

/// Screen width breakpoints (in logical pixels).
class Breakpoints {
  static const double tablet = 700; // below this = phone
  static const double desktop = 1100; // above this = laptop / desktop
}

bool isMobile(BuildContext c) => MediaQuery.sizeOf(c).width < Breakpoints.tablet;
bool isDesktop(BuildContext c) => MediaQuery.sizeOf(c).width >= Breakpoints.desktop;

/// Keeps content centered and not wider than [maxWidth].
/// Wrap a screen's body with this so it does not stretch on big screens.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 1200,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A product grid that adds columns automatically as the screen gets wider:
/// about 2 columns on a phone, 3 to 4 on a tablet, 5 or more on a laptop.
/// Use it in place of your current gridDelegate.
SliverGridDelegate productGridDelegate({double aspectRatio = 0.65}) {
  return SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 220, // each card is at most 220 px wide
    childAspectRatio: aspectRatio,
    crossAxisSpacing: 10,
    mainAxisSpacing: 10,
  );
}

/// A smarter product grid. Give it the REAL width available to the grid
/// (use SliverLayoutBuilder or LayoutBuilder) and it picks the number of
/// columns and a card height that always leaves room for the text.
/// - [maxCardWidth]: widest a card may get (more columns appear on big screens)
/// - [imageRatio]: image height compared to card width (1.2 = a tall image)
/// - [textHeight]: space for brand, name and price under the image.
///   If a card shows yellow/black overflow stripes, increase this number.
SliverGridDelegate productGridDelegateForWidth(
    double width, {
      double maxCardWidth = 220,
      double spacing = 10,
      double imageRatio = 1.2,
      double textHeight = 105,
    }) {
  final cols = (width / (maxCardWidth + spacing)).ceil().clamp(1, 12);
  final cardW = (width - spacing * (cols - 1)) / cols;
  final cardH = cardW * imageRatio + textHeight;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: cols,
    crossAxisSpacing: spacing,
    mainAxisSpacing: spacing,
    childAspectRatio: cardW / cardH,
  );
}

class NavItem {
  final String label;
  final Widget icon;
  final Widget? selectedIcon;
  const NavItem({required this.label, required this.icon, this.selectedIcon});
}

/// Phone: bottom navigation bar.
/// Tablet / laptop: a side navigation rail (expanded with labels on laptops).
class ResponsiveShell extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelected;
  final List<Widget> pages;
  final List<NavItem> items;
  final Widget? floatingActionButton;

  const ResponsiveShell({
    super.key,
    required this.index,
    required this.onSelected,
    required this.pages,
    required this.items,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;

    // Phones, and short screens such as a phone turned sideways,
    // use the bottom bar. The side menu needs about 480 px of height.
    if (width < Breakpoints.tablet || size.height < 480) {
      return Scaffold(
        body: IndexedStack(index: index, children: pages),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: onSelected,
          destinations: [
            for (final i in items)
              NavigationDestination(
                icon: i.icon,
                selectedIcon: i.selectedIcon ?? i.icon,
                label: i.label,
              ),
          ],
        ),
      );
    }

    final extended = width >= Breakpoints.desktop;
    return Scaffold(
      floatingActionButton: floatingActionButton,
      body: Row(children: [
        NavigationRail(
          extended: extended,
          selectedIndex: index,
          onDestinationSelected: onSelected,
          labelType: extended ? null : NavigationRailLabelType.all,
          destinations: [
            for (final i in items)
              NavigationRailDestination(
                icon: i.icon,
                selectedIcon: i.selectedIcon ?? i.icon,
                label: Text(i.label),
              ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: ResponsiveCenter(
            maxWidth: 1200,
            child: IndexedStack(index: index, children: pages),
          ),
        ),
      ]),
    );
  }
}
