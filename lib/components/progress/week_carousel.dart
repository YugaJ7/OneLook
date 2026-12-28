import 'package:flutter/material.dart';
import 'package:onelook/components/style/text.dart';
import 'package:onelook/constants/app_color.dart';
import 'package:onelook/data/utils/week_label.dart';

/// Horizontal week selector; the selected week is a purple pill and scrolls
/// into view automatically.
class WeekCarousel extends StatefulWidget {
  final List<DateTime> weeks;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  const WeekCarousel({
    super.key,
    required this.weeks,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<WeekCarousel> createState() => _WeekCarouselState();
}

class _WeekCarouselState extends State<WeekCarousel> {
  late final List<GlobalKey> _keys =
      List.generate(widget.weeks.length, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _scrollToSelected(animate: false);
  }

  @override
  void didUpdateWidget(covariant WeekCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        oldWidget.weeks.length != widget.weeks.length) {
      _scrollToSelected(animate: true);
    }
  }

  void _scrollToSelected({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index =
          widget.weeks.indexWhere((w) => _sameDay(w, widget.selected));
      if (index < 0 || index >= _keys.length) return;
      final ctx = _keys[index].currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: animate ? const Duration(milliseconds: 250) : Duration.zero,
        curve: Curves.easeOut,
      );
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (int i = 0; i < widget.weeks.length; i++)
            _WeekPill(
              key: _keys[i],
              start: widget.weeks[i],
              isSelected: _sameDay(widget.weeks[i], widget.selected),
              onTap: () => widget.onSelect(widget.weeks[i]),
            ),
        ],
      ),
    );
  }
}

class _WeekPill extends StatelessWidget {
  final DateTime start;
  final bool isSelected;
  final VoidCallback onTap;

  const _WeekPill({
    super.key,
    required this.start,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 8 : 0),
        child: Material(
          color: isSelected ? AppColors.purplePlum : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: EdgeInsets.symmetric(
                  horizontal: isSelected ? 16 : 8, vertical: 8),
              alignment: Alignment.center,
              child: Text(
                isSelected ? weekTitle(start) : weekShortTitle(start),
                style: isSelected
                    ? TextStyles.withColor(textcolor: AppColors.white).headline2
                    : TextStyles.withColor(textcolor: AppColors.darkGrey)
                        .headline3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
