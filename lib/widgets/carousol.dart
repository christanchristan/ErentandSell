import 'package:flutter/material.dart';

class Carroussel extends StatefulWidget {
  const Carroussel({super.key});

  @override
  _CarrousselState createState() => _CarrousselState();
}

class _CarrousselState extends State<Carroussel> {
  late PageController controller;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    controller = PageController(
      initialPage: currentPage,
      keepPage: false,
      viewportFraction: 0.6,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          child: PageView.builder(
            onPageChanged: (value) {
              setState(() {
                currentPage = value;
              });
            },
            controller: controller,
            itemBuilder: (context, index) => _builder(index),
          ),
        ),
      ),
    );
  }

  Widget _builder(int index) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double value = 0.5;
        if (controller.hasClients && controller.position.hasContentDimensions) {
          value = controller.page! - index;
          value = (1 - (value.abs() * 0.5)).clamp(0.0, 1.0);
        }

        return Center(
          child: SizedBox(
            height: Curves.easeOut.transform(value) * 300,
            width: Curves.easeOut.transform(value) * 350,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(4.0),
        color: index % 2 == 0 ? Colors.blue : Colors.red,
      ),
    );
  }
}
