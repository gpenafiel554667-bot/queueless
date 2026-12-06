import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_strings.dart';
import '../../core/cloudinary_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/place_image.dart';
import '../../data/repositories/photo_repository.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/super_admin_repository.dart';
import '../../domain/photo_rules.dart';
import '../admin/admin_helpers.dart';
import 'place_photos_view_model.dart';

class PlacePhotosScreen extends StatelessWidget {
  const PlacePhotosScreen({
    super.key,
    required this.placeId,
    this.ownerMode = false,
  });
  final String placeId;
  final bool ownerMode;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => PlacePhotosViewModel(
      placeId: placeId,
      photos: c.read<PhotoRepository>(),
      savePhotos: (id, urls) => ownerMode
          ? c.read<AdminRepository>().savePhotos(id, urls)
          : c.read<SuperAdminRepository>().setPhotos(id, urls),
      places: c.read<PlaceRepository>(),
    ),
    child: const _View(),
  );
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _remove(
    BuildContext context,
    PlacePhotosViewModel vm,
    String url,
  ) async {
    final strings = AppStrings.of(context);
    final ok = await confirmDialog(
      context,
      title: strings.text('Remove this photo?'),
      message: strings.text(
        'It is removed from the app. The file stays in your Cloudinary account until you delete it there.',
      ),
      action: strings.text('Remove'),
    );
    if (!ok || !context.mounted) return;
    await vm.remove.execute(url);
    if (context.mounted) toastFailure(context, vm.remove.result);
  }

  Future<void> _makeMain(
    BuildContext context,
    PlacePhotosViewModel vm,
    String url,
  ) async {
    await vm.makeMain.execute(url);
    if (context.mounted) toastFailure(context, vm.makeMain.result);
  }

  Widget _tile(
    BuildContext context,
    PlacePhotosViewModel vm,
    String url,
    int index,
    bool busy,
  ) {
    final strings = AppStrings.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PlaceImage(
            url,
            width: 500,
            label: strings
                .text('Photo {number}')
                .replaceAll('{number}', '${index + 1}'),
          ),
          if (index == 0)
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: context.queueLessColors.overlay,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  strings.text('Main'),
                  style: TextStyle(
                    color: context.queueLessColors.onOverlay,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          Positioned(
            right: 4,
            top: 4,
            child: IconButton.filledTonal(
              tooltip: strings.text('Remove photo'),
              onPressed: busy ? null : () => _remove(context, vm, url),
              icon: Icon(Icons.close),
            ),
          ),
          if (index != 0)
            Positioned(
              left: 8,
              bottom: 8,
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: busy ? null : () => _makeMain(context, vm, url),
                child: Text(strings.text('Make main')),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlacePhotosViewModel>();
    final strings = AppStrings.of(context);
    final place = vm.place;

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: strings.text('Something went wrong'),
        message: vm.error!,
      );
    } else if (place == null) {
      body = EmptyState(
        title: strings.text('Place not found'),
        message: strings.text('This place may have been removed.'),
      );
    } else {
      body = ListenableBuilder(
        listenable: Listenable.merge([vm.add, vm.remove, vm.makeMain]),
        builder: (context, _) {
          final busy =
              vm.add.running || vm.remove.running || vm.makeMain.running;
          final urls = vm.photos;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!CloudinaryConfig.isConfigured) ...[
                HintLine(
                  strings.text(
                    'Photo upload is not set up yet. Add your Cloudinary names in lib/core/cloudinary_config.dart.',
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                strings
                    .text(
                      '{count}/{max} photos. The first one is the main photo.',
                    )
                    .replaceAll('{count}', '${urls.length}')
                    .replaceAll('{max}', '${PhotoRules.maxPhotos}'),
                style: TextStyle(color: context.queueLessColors.muted),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: urls.isEmpty
                    ? EmptyState(
                        title: strings.text('No photos yet'),
                        message: strings.text(
                          'Add photos so customers can see the place.',
                        ),
                      )
                    : GridView.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 4 / 3,
                        children: [
                          for (var i = 0; i < urls.length; i++)
                            _tile(context, vm, urls[i], i, busy),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: (busy || !vm.canAdd)
                    ? null
                    : () => runCommand(context, vm.add),
                child: Text(
                  vm.add.running
                      ? strings.text('Uploading...')
                      : vm.canAdd
                      ? strings.text('Add photo')
                      : strings.text('Photo limit reached'),
                ),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.queueLessColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(place?.name ?? strings.text('Photos')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: body,
        ),
      ),
    );
  }
}
