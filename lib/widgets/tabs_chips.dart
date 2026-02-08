import 'package:flutter/material.dart';
import 'package:home_rent/utils/utils.dart';

class HorizontalList extends StatefulWidget {
  final List<Widget> children;
  final ScrollPhysics? scrollPhysics;

  const HorizontalList({
    super.key,
    required this.children,          // required non-nullable
    this.scrollPhysics,             // optional nullable
  });

  @override
  State<StatefulWidget> createState() => _HorizontalListState();
}

class _HorizontalListState extends State<HorizontalList> {
  late Screen size;  // late since it will be initialized in build

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    return Container(
      padding: EdgeInsets.all(size.getWidthPx(4)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: widget.scrollPhysics ?? ClampingScrollPhysics(),  // use default if null
        child: Row(
          children: widget.children,
        ),
      ),
    );
  }
}
