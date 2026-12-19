import 'package:curely/core/global_cubits/active_profile_cubit/active_profile_cubit.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/get_it.dart';
import 'package:curely/features/profile/domain/repos/dependents_repo.dart';
import 'package:curely/features/profile/presentation/cubits/manage_dependents_cubit/manage_dependents_cubit.dart';
import 'package:curely/features/records/presentation/views/my_records_view.dart';
import 'package:curely/features/home/presentation/views/favorite_view.dart';
import 'package:curely/features/home/presentation/views/home_view.dart';
import 'package:curely/features/home/presentation/views/search_view.dart';
import 'package:curely/features/home/presentation/views/widgets/custom_bottom_nav_bar.dart';
import 'package:curely/features/profile/presentation/views/profile_view.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int currentViewIndex = 0;
  final GlobalKey<CurvedNavigationBarState> _bottomNavigationKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ManageDependentsCubit(
        dependentsRepo: getIt<DependentsRepo>(),
        activeProfileCubit: context.read<ActiveProfileCubit>(),
        userDataRepo: getIt<UserDataRepo>(),
      )..getDependents(),
      child: Scaffold(
        bottomNavigationBar: CustomBottomNavBar(
          bottomNavigationKey: _bottomNavigationKey,
          onTap: (index) {
            ScaffoldMessenger.of(context).clearSnackBars();
            setState(() {
              currentViewIndex = index;
            });
          },
        ),
        body: [
          HomeView(bottomNavigationKey: _bottomNavigationKey),
          MyRecordsView(),
          SearchView(),
          FavoriteView(),
          ProfileView(),
        ][currentViewIndex],
      ),
    );
  }
}
