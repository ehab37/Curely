import 'package:curely/core/global_cubits/active_profile_cubit/active_profile_cubit.dart';
import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/get_it.dart';
import 'package:curely/core/utils/info_box.dart';
import 'package:curely/features/profile/presentation/cubits/manage_dependents_cubit/manage_dependents_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'add_profile_widget.dart';
import 'dependents_loading_widget.dart';
import 'profile_icon_and_name.dart';
import 'profile_switcher_heading.dart';

class ProfileSwitcherWidget extends StatelessWidget {
  const ProfileSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final activeProfileCubit = context.watch<ActiveProfileCubit>();
    final mainUser = getIt<UserDataRepo>().getUserDataLocally();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileSwitcherHeading(),
        BlocConsumer<ManageDependentsCubit, ManageDependentsState>(
          listener: (context, state) {
            if (state is GetDependentsFailure) {
              InfoBox.errorFloatingBox(context, state.errMessage);
            }
          },
          builder: (context, state) {
            List<Map<String, String>> profiles = [
              {
                'id': mainUser.uId,
                'name': context.tr("me"),
                'imageUrl': '${mainUser.imageUrl}',
              },
            ];

            if (state is GetDependentsSuccess) {
              profiles.addAll(
                state.dependents
                    .map((d) => {'id': d.docId!, 'name': d.name})
                    .toList(),
              );
            }

            final startupIndex = profiles.indexWhere(
              (p) => p['id'] == activeProfileCubit.startupProfileId,
            );
            if (startupIndex > 1) {
              profiles.insert(1, profiles.removeAt(startupIndex));
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.horizontalSpacing,
                  ...profiles.asMap().entries.expand((entry) {
                    final index = entry.key;
                    final profile = entry.value;
                    final bool isActive =
                        activeProfileCubit.activeProfileId == profile['id'];

                    return [
                      GestureDetector(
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
                          profileImage: profile['imageUrl'],
                        ),
                      ),
                      if (index == 0)
                        SizedBox(
                          height: 60,
                          child: VerticalDivider(thickness: 2, width: 24),
                        ),
                    ];
                  }),
                  state is ManageDependentsLoading
                      ? DependentsLoadingWidget()
                      : AddProfileWidget(),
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
