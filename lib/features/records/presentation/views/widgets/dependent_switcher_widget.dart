import 'package:curely/core/global_cubits/active_profile_cubit/active_dependent_cubit.dart';
import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/get_it.dart';
import 'package:curely/core/utils/info_box.dart';
import 'package:curely/features/profile/presentation/cubits/manage_dependents_cubit/manage_dependents_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'add_dependent_icon.dart';
import 'dependents_loading_widget.dart';
import 'dependent_icon_and_name.dart';
import 'dependent_switcher_heading.dart';

class DependentSwitcherWidget extends StatelessWidget {
  const DependentSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final activeDependentCubit = context.watch<ActiveDependentCubit>();
    final mainUser = getIt<UserDataRepo>().getUserDataLocally();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DependentSwitcherHeading(),
        BlocConsumer<ManageDependentsCubit, ManageDependentsState>(
          listener: (context, state) {
            if (state is GetDependentsFailure) {
              InfoBox.errorFloatingBox(context, state.errMessage);
            }
          },
          builder: (context, state) {
            List<Map<String, String>> dependents = [
              {
                'id': mainUser.uId,
                'name': context.tr("me"),
                'imageUrl': '${mainUser.imageUrl}',
              },
            ];

            if (state is GetDependentsSuccess) {
              dependents.addAll(
                state.dependents
                    .map((d) => {'id': d.docId!, 'name': d.name})
                    .toList(),
              );
            }

            final startupIndex = dependents.indexWhere(
              (p) => p['id'] == activeDependentCubit.startupDependentId,
            );
            if (startupIndex > 1) {
              dependents.insert(1, dependents.removeAt(startupIndex));
            }

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.horizontalSpacing,
                  ...dependents.asMap().entries.expand((entry) {
                    final index = entry.key;
                    final dependent = entry.value;
                    final bool isActive =
                        activeDependentCubit.activeDependentId ==
                        dependent['id'];

                    return [
                      GestureDetector(
                        onTap: () {
                          if (!isActive) {
                            activeDependentCubit.switchDependent(
                              id: dependent['id']!,
                              name: dependent['name']!,
                            );
                          }
                        },
                        child: DependentIconAndName(
                          isActive: isActive,
                          dependentName: dependent['name']!,
                          dependentImage: dependent['imageUrl'],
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
                      : AddDependentIcon(),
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
