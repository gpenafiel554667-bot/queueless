import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/place_card.dart';
import '../../core/widgets/motion.dart';
import '../../data/repositories/place_repository.dart';
import '../auth/auth_view_model.dart';
import '../place/place_details_screen.dart';
import 'home_view_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => HomeViewModel(c.read<PlaceRepository>()),
    child: const _HomeView(),
  );
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  String _greeting(String name, AppStrings strings) {
    final h = DateTime.now().hour;
    final hello = h < 12
        ? strings.text('Good morning')
        : h < 18
        ? strings.text('Good afternoon')
        : strings.text('Good evening');
    return name.isEmpty ? hello : '$hello, $name';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final auth = context.watch<AuthViewModel>();
    final strings = AppStrings.of(context);
    final name = (auth.user?.displayName ?? '').trim().split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _greeting(name, strings),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (auth.user?.isAnonymous != true)
                    IconButton(
                      tooltip: strings.text('Log out'),
                      onPressed: auth.signOut,
                      icon: Icon(Icons.logout),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: vm.setQuery,
                decoration: InputDecoration(
                  hintText: strings.text('Search places'),
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: context.queueLessColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: context.queueLessColors.border,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: context.queueLessColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final f in vm.filters)
                    ChoiceChip(
                      label: Text(f == 'All' ? strings.text('All') : f),
                      selected: vm.filter == f,
                      showCheckmark: false,
                      selectedColor: context.queueLessColors.primary,
                      backgroundColor: context.queueLessColors.doneBackground,
                      labelStyle: TextStyle(
                        color: vm.filter == f
                            ? context.queueLessColors.onPrimary
                            : context.queueLessColors.doneForeground,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      onSelected: (_) => vm.setFilter(f),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(child: _Body(vm: vm)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.vm});
  final HomeViewModel vm;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    if (vm.loading) {
      return ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (_, _) => const SkeletonBox(),
      );
    }

    if (vm.error != null) {
      return EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    }

    final places = vm.places;

    if (places.isEmpty) {
      return EmptyState(
        title: strings.text('No places found'),
        message: strings.text('Try another word or choose a different filter.'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: places.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, i) => FadeSlideIn(
        key: ValueKey(places[i].id),
        delay: Duration(milliseconds: 60 * (i < 6 ? i : 6)),
        child: PlaceCard(
          place: places[i],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PlaceDetailsScreen(placeId: places[i].id),
            ),
          ),
        ),
      ),
    );
  }
}
