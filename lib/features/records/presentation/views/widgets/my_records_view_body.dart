import 'package:curely/core/helpers/extensions.dart';
import 'package:flutter/material.dart';
import 'add_records_section.dart';
import 'display_records_section.dart';
import 'dependent_switcher_widget.dart';

class MyRecordsViewBody extends StatelessWidget {
  const MyRecordsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        DependentSwitcherWidget(),
        12.verticalSpacing,
        DisplayRecordsSection(),
        16.verticalSpacing,
        AddRecordsSection(),
        16.verticalSpacing,
      ],
    );
  }
}
