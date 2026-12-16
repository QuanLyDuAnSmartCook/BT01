import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'navigation.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});
  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  int _mode = 0; // 0 = ngày, 1 = tuần
  DateTime _day = dayOnly(DateTime.now());

  DateTime get _monday => _day.subtract(Duration(days: _day.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final week = List.generate(7, (i) => _monday.add(Duration(days: i)));
    return Scaffold(
      appBar: AppBar(title: const Text('Thực đơn của tôi')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) => MaxW(
          w: 980,
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 40), children: [
            Row(children: [
              Expanded(
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: AppColors.primary,
                      selectedForegroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                      backgroundColor: Colors.white),
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Theo ngày'), icon: Icon(Icons.today_rounded)),
                    ButtonSegment(value: 1, label: Text('Theo tuần'), icon: Icon(Icons.view_week_rounded)),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              IconButton.filledTonal(
                style: IconButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () => setState(() => _day = _day.subtract(const Duration(days: 7))),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text('Tuần ${fmtDM(week.first)} – ${fmtDM(week.last)}',
                    textAlign: TextAlign.center, style: tx(15, w: FontWeight.w700)),
              ),
              IconButton.filledTonal(
                style: IconButton.styleFrom(backgroundColor: Colors.white),
                onPressed: () => setState(() => _day = _day.add(const Duration(days: 7))),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ]),
            const SizedBox(height: 12),
            if (_mode == 0) ...[_strip(week), const SizedBox(height: 18), ..._dayView()] else _weekView(week),
          ]),
        ),
      ),
    );
  }

  Widget _strip(List<DateTime> week) {
    final today = dayOnly(DateTime.now());
    return Row(children: [
      for (final d in week)
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _day = d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: sameDay(d, _day) ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: sameDay(d, today) && !sameDay(d, _day) ? AppColors.primary : AppColors.line, width: 1.4),
              ),
              child: Column(children: [
                Text(wdShort(d), style: tx(11.5, w: FontWeight.w600, color: sameDay(d, _day) ? Colors.white70 : AppColors.muted)),
                const SizedBox(height: 4),
                Text('${d.day}', style: tx(16, w: FontWeight.w800, color: sameDay(d, _day) ? Colors.white : AppColors.ink)),
                const SizedBox(height: 4),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: app.mealsOn(d).isEmpty ? Colors.transparent : (sameDay(d, _day) ? Colors.white : AppColors.primary),
                  ),
                ),
              ]),
            ),
          ),
        ),
    ]);
  }

  List<Widget> _dayView() {
    return [
      Text('${wdFull(_day)}, ${fmtDMY(_day)}', style: hd(22)),
      const SizedBox(height: 14),
      for (var s = 0; s < kSlots.length; s++) ...[
        Row(children: [
          Text(kSlots[s].$2, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Expanded(child: Text(kSlots[s].$1, style: tx(16, w: FontWeight.w700))),
          TextButton.icon(
            onPressed: () => showMealSheet(context, date: _day, slot: s),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Thêm món'),
          ),
        ]),
        const SizedBox(height: 6),
        ..._slotEntries(app.mealsOn(_day, s)),
        const SizedBox(height: 14),
      ],
    ];
  }

  List<Widget> _slotEntries(List<MealEntry> items) {
    if (items.isEmpty) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line, width: 1.5)),
          child: Text('Chưa có món nào', textAlign: TextAlign.center, style: tx(13, color: AppColors.muted)),
        ),
      ];
    }
    return [
      for (final m in items)
        Builder(builder: (context) {
          final r = app.recipeById(m.recipeId);
          if (r == null) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line), boxShadow: softShadow),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => openRecipe(context, r.id),
              child: Row(children: [
                FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 64, height: 64, radius: 16, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.name, style: tx(15, w: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${r.minutes} phút · ${r.difficulty.label} · ${r.servings} người', style: tx(12.5, color: AppColors.muted)),
                  ]),
                ),
                IconButton(
                  tooltip: 'Xóa khỏi thực đơn',
                  onPressed: () {
                    app.removeMeal(m.id);
                    toast(context, 'Đã xóa "${r.name}" khỏi thực đơn');
                  },
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.muted),
                ),
              ]),
            ),
          );
        }),
    ];
  }

  Widget _weekView(List<DateTime> week) {
    return LayoutBuilder(builder: (context, box) {
      final cols = box.maxWidth >= 720 ? 2 : 1;
      final w = (box.maxWidth - 14 * (cols - 1)) / cols;
      final today = dayOnly(DateTime.now());
      return Wrap(spacing: 14, runSpacing: 14, children: [
        for (final d in week)
          SizedBox(
            width: w,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: sameDay(d, today) ? AppColors.primary : AppColors.line, width: sameDay(d, today) ? 1.8 : 1),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() {
                        _day = d;
                        _mode = 0;
                      }),
                      child: Text('${wdFull(d)} · ${fmtDM(d)}', style: tx(14.5, w: FontWeight.w800, color: sameDay(d, today) ? AppColors.primary : AppColors.ink)),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Thêm món',
                    onPressed: () => showMealSheet(context, date: d),
                    icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                  ),
                ]),
                for (var s = 0; s < kSlots.length; s++) ...[
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 74, child: Padding(padding: const EdgeInsets.only(top: 8), child: Text('${kSlots[s].$2} ${kSlots[s].$1.replaceAll('Bữa ', '')}', style: tx(12.5, color: AppColors.muted)))),
                    Expanded(
                      child: Builder(builder: (context) {
                        final items = app.mealsOn(d, s);
                        if (items.isEmpty) return Padding(padding: const EdgeInsets.only(top: 8), child: Text('—', style: tx(13, color: AppColors.muted)));
                        return Wrap(spacing: 6, runSpacing: 4, children: [
                          for (final m in items)
                            InputChip(
                              backgroundColor: AppColors.primarySoft,
                              side: BorderSide.none,
                              label: Text(app.recipeById(m.recipeId)?.name ?? '', style: tx(12.5, w: FontWeight.w600)),
                              onPressed: () => openRecipe(context, m.recipeId),
                              onDeleted: () => app.removeMeal(m.id),
                              deleteIconColor: AppColors.primary,
                            ),
                        ]);
                      }),
                    ),
                  ]),
                ],
              ]),
            ),
          ),
      ]);
    });
  }
}

/// Chọn ngày + bữa + món để thêm vào thực đơn. Nếu đã biết món (từ trang chi tiết) thì chỉ chọn ngày/bữa.
Future<void> showMealSheet(BuildContext context, {String? recipeId, DateTime? date, int? slot}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _MealSheet(recipeId: recipeId, date: date, slot: slot),
  );
}

class _MealSheet extends StatefulWidget {
  final String? recipeId;
  final DateTime? date;
  final int? slot;
  const _MealSheet({this.recipeId, this.date, this.slot});
  @override
  State<_MealSheet> createState() => _MealSheetState();
}

class _MealSheetState extends State<_MealSheet> {
  late DateTime _date = widget.date ?? dayOnly(DateTime.now());
  late int _slot = widget.slot ?? 1;
  String? _rid;
  String _q = '';

  @override
  void initState() {
    super.initState();
    _rid = widget.recipeId;
  }

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) => dayOnly(DateTime.now()).add(Duration(days: i)));
    final list = app.recipes.where((r) => fold(r.name).contains(fold(_q))).toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 18, 22, 18 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Thêm vào thực đơn', style: hd(22)),
          const SizedBox(height: 14),
          Text('Chọn ngày', style: tx(13, w: FontWeight.w700, color: AppColors.muted)),
          const SizedBox(height: 8),
          SizedBox(
            height: 70,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final d in {...days, _date})
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _date = d),
                    child: Container(
                      width: 62,
                      decoration: BoxDecoration(
                        color: sameDay(d, _date) ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: sameDay(d, _date) ? AppColors.primary : AppColors.line, width: 1.3),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(wdShort(d), style: tx(11.5, color: sameDay(d, _date) ? Colors.white70 : AppColors.muted)),
                        Text('${d.day}/${d.month}', style: tx(14, w: FontWeight.w800, color: sameDay(d, _date) ? Colors.white : AppColors.ink)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          Text('Chọn bữa', style: tx(13, w: FontWeight.w700, color: AppColors.muted)),
          const SizedBox(height: 8),
          Row(children: [
            for (var s = 0; s < kSlots.length; s++) ...[
              if (s > 0) const SizedBox(width: 8),
              FilterPill(label: kSlots[s].$1, emoji: kSlots[s].$2, selected: _slot == s, onTap: () => setState(() => _slot = s)),
            ],
          ]),
          if (widget.recipeId == null) ...[
            const SizedBox(height: 14),
            TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(hintText: 'Tìm món để thêm…', prefixIcon: Icon(Icons.search_rounded)),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: ListView(shrinkWrap: true, children: [
                for (final r in list)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 46, height: 46, radius: 14, size: 22),
                    title: Text(r.name, style: tx(14.5, w: FontWeight.w600)),
                    subtitle: Text('${r.minutes} phút · ${r.difficulty.label}', style: tx(12, color: AppColors.muted)),
                    trailing: Icon(_rid == r.id ? Icons.check_circle_rounded : Icons.circle_outlined, color: _rid == r.id ? AppColors.primary : AppColors.line),
                    onTap: () => setState(() => _rid = r.id),
                  ),
              ]),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _rid == null
                  ? null
                  : () {
                      final m = ScaffoldMessenger.of(context);
                      app.addMeal(_date, _slot, _rid!);
                      Navigator.of(context).pop();
                      m.showSnackBar(SnackBar(content: Text('Đã thêm vào ${kSlots[_slot].$1.toLowerCase()} · ${wdFull(_date)} ${fmtDM(_date)}')));
                    },
              child: const Text('Thêm vào thực đơn'),
            ),
          ),
        ]),
      ),
    );
  }
}
