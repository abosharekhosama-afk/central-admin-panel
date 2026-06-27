import 'package:admin_store_app/core/common/widgets/anim/delayed_fadeIn.dart';
import 'package:flutter/material.dart';

class BaseScreen extends StatelessWidget {
  final Widget child;
  const BaseScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TDelayedFadeIn(delayInMilliseconds: 200, child: child);
  }
}
