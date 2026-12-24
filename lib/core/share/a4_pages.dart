import 'package:flutter/widgets.dart';

/// A fixed-height piece of an A4 document. [repeatsHeader]: a table row,
/// so a page that starts with it repeats the table's header first.
class A4Block {
  const A4Block(this.height, this.child, {this.repeatsHeader = false});

  final double height;
  final Widget child;
  final bool repeatsHeader;
}

/// Margins and footer of every A4 page (points).
const a4Margin = EdgeInsets.fromLTRB(32, 30, 32, 22);
const a4FooterHeight = 18.0;

/// Room for blocks on one page.
const a4ContentHeight = 841.89 - 30 - 22 - a4FooterHeight - 6;

/// Splits [blocks] into pages. A table row that opens a new page gets
/// [header] (the table's header block) above it.
List<List<Widget>> paginateA4(List<A4Block> blocks, {A4Block? header}) {
  final pages = <List<Widget>>[];
  var cur = <Widget>[];
  var used = 0.0;
  for (final b in blocks) {
    if (used + b.height > a4ContentHeight && cur.isNotEmpty) {
      pages.add(cur);
      cur = <Widget>[];
      used = 0;
      if (b.repeatsHeader && header != null) {
        cur.add(SizedBox(height: header.height, child: header.child));
        used += header.height;
      }
    }
    cur.add(SizedBox(height: b.height, child: b.child));
    used += b.height;
  }
  pages.add(cur);
  return pages;
}

/// One A4 page: white, margins, blocks from the top, footer at the bottom.
class A4Page extends StatelessWidget {
  const A4Page({
    super.key,
    required this.rtl,
    required this.footer,
    required this.style,
    required this.children,
  });

  final bool rtl;
  final String footer;
  final TextStyle style;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: DefaultTextStyle(
        style: style,
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Padding(
            padding: a4Margin,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...children,
                const Spacer(),
                SizedBox(
                  height: a4FooterHeight,
                  child: Center(child: Text(footer, style: style)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
