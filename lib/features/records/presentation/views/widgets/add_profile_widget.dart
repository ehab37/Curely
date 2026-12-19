import 'package:curely/core/constants/app_routes_constant.dart';
import 'package:curely/features/profile/presentation/cubits/manage_dependents_cubit/manage_dependents_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'profile_icon_and_name.dart';

class AddProfileWidget extends StatelessWidget {
  const AddProfileWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        GoRouter.of(context).push(
          AppRoutesConstants.kManageDependentsView,
          extra: context.read<ManageDependentsCubit>(),
        );
      },
      child: ProfileIconAndName(
        isActive: false,
        profileName: context.tr("add_profile"),
        isAddButton: true,
      ),
    );
  }
}
