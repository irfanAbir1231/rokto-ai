import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/app_page_app_bar.dart';

class PlaceholderScreen extends ConsumerWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppPageAppBar.drawer(title: title),
      body: Center(child: Text('$title Screen Placeholder')),
    );
  }
}
