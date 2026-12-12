import 'package:curely/core/widgets/build_custom_app_bar.dart';
import 'package:curely/features/records/presentation/views/widgets/my_records_view_body.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MyRecordsView extends StatelessWidget {
  const MyRecordsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildCustomAppBar(
        title: context.tr("my_records"),
        icon: FontAwesomeIcons.houseMedical,
      ),
      body: const SafeArea(child: MyRecordsViewBody()),
    );
  }
}
