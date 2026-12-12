import 'package:curely/core/constants/app_routes_constant.dart';
import 'package:curely/core/constants/spacing_constants.dart';
import 'package:curely/core/global_cubits/active_profile_cubit/active_profile_cubit.dart';
import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/get_it.dart';
import 'package:curely/core/utils/info_box.dart';
import 'package:curely/core/widgets/custom_loading_indicator.dart';
import 'package:curely/features/records/presentation/views/widgets/profile_icon_and_name.dart';
import 'package:curely/features/profile/presentation/cubits/manage_dependents_cubit/manage_dependents_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfileSwitcherWidget extends StatelessWidget {
  const ProfileSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final activeProfileCubit = context.watch<ActiveProfileCubit>();
    final mainUser = getIt<UserDataRepo>().getUserDataLocally();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SpacingConstants.horizontalPadding,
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
        ),
        BlocConsumer<ManageDependentsCubit, ManageDependentsState>(
          listener: (context, state) {
            if (state is GetDependentsFailure) {
              InfoBox.errorFloatingBox(context, state.errMessage);
            }
          },
          builder: (context, state) {
            List<Map<String, String>> profiles = [
              {'id': mainUser.uId, 'name': context.tr("me")},
            ];

            if (state is GetDependentsSuccess) {
              profiles.addAll(
                state.dependents
                    .map((d) => {'id': d.docId!, 'name': d.name})
                    .toList(),
              );
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  24.horizontalSpacing,
                  ...profiles.map((profile) {
                    final bool isActive =
                        activeProfileCubit.activeProfileId == profile['id'];

                    return GestureDetector(
                      onTap: () {
                        if (!isActive) {
                          activeProfileCubit.switchProfile(
                            id: profile['id']!,
                            name: profile['name']!,
                          );
                        }
                      },
                      child: ProfileIconAndName(
                        isActive: isActive,
                        profileName: profile['name']!,
                      ),
                    );
                  }),
                  state is ManageDependentsLoading
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 16.0,
                          ),
                          child: CustomLoadingIndicator(),
                        )
                      : GestureDetector(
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
                        ),
                  24.horizontalSpacing,
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
