import 'package:flutter/material.dart';

import '../organisms/account_sheet.dart';

/// Layout for the main tabs: title bar with the account button, then the body.
class PageTemplate extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? floatingActionButton;

  const PageTemplate({
    super.key,
    required this.title,
    required this.body,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => AccountSheet.show(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(top: false, child: body),
      floatingActionButton: floatingActionButton,
    );
  }
}
