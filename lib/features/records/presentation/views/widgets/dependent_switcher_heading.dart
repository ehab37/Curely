import 'package:curely/core/constants/app_routes_constant.dart';
import 'package:curely/core/constants/spacing_constants.dart';
import 'package:curely/features/profile/presentation/cubits/manage_dependents_cubit/manage_dependents_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DependentSwitcherHeading extends StatelessWidget {
  const DependentSwitcherHeading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: SpacingConstants.horizontalPadding,
        end: 4,
      ),
      child: Row(
        children: [
          Text(
            context.tr("family_profiles"),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              GoRouter.of(context).push(
                AppRoutesConstants.kManageDependentsView,
                extra: context.read<ManageDependentsCubit>(),
              );
            },
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 30),
          ),
        ],
      ),
    );
  }
}
