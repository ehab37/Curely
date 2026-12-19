import 'package:curely/core/widgets/custom_loading_indicator.dart';
import 'package:flutter/material.dart';

class DependentsLoadingWidget extends StatelessWidget {
  const DependentsLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16.0, top: 16),
      child: CustomLoadingIndicator(),
    );
  }
}
