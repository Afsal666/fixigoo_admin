import 'package:flutter/material.dart';

class EmptyPlaceholder extends StatelessWidget {
  const EmptyPlaceholder({super.key, this.message = 'Coming soon'});
  final String message;
  @override
  Widget build(BuildContext context) {
    return Center(child: Text(message));
  }
}


