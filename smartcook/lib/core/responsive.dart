import 'package:flutter/material.dart';

/// Điểm ngắt giao diện: < 720 = điện thoại, >= 720 = máy tính bảng / web.
bool isWide(BuildContext c) => MediaQuery.of(c).size.width >= 720;

class MaxW extends StatelessWidget {
  final double w;
  final Widget child;
  const MaxW({super.key, this.w = 1100, required this.child});
  @override
  Widget build(BuildContext context) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: w), child: child));
}

const kSlots = [
  ('Bữa sáng', '🌅'),
  ('Bữa trưa', '☀️'),
  ('Bữa tối', '🌙'),
];

const _wd = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
const _wdFull = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];
String wdShort(DateTime d) => _wd[d.weekday - 1];
String wdFull(DateTime d) => _wdFull[d.weekday - 1];
String two(int n) => n.toString().padLeft(2, '0');
String fmtDM(DateTime d) => '${two(d.day)}/${two(d.month)}';
String fmtDMY(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';
DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
String fmtNum(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// Bỏ dấu tiếng Việt để tìm kiếm "ga" vẫn ra "gà".
String fold(String s) {
  const groups = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };
  var out = s.toLowerCase();
  groups.forEach((k, v) {
    for (final ch in v.split('')) {
      out = out.replaceAll(ch, k);
    }
  });
  return out;
}
