import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/result.dart';
import '../../core/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../../core/widgets/place_image.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/place.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/queue_repository.dart';
import 'join_confirmation_screen.dart';
import 'place_details_view_model.dart';

class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (c) => PlaceDetailsViewModel(
      places: c.read<PlaceRepository>(),
      queues: c.read<QueueRepository>(),
      placeId: placeId,
    ),
    child: const _View(),
  );
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final vm = context.watch<PlaceDetailsViewModel>();
    final place = vm.place;

    final body = place == null
        ? vm.loading
              ? const Center(child: CircularProgressIndicator())
              : vm.error != null
              ? EmptyState(
                  title: strings.text('Something went wrong'),
                  message: vm.error!,
                )
              : EmptyState(
                  title: strings.text('Place not found'),
                  message: strings.text('This place may have been removed.'),
                )
        : CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 260,
                backgroundColor: context.queueLessColors.overlay,
                foregroundColor: context.queueLessColors.onOverlay,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: _Gallery(
                    type: place.type,
                    photos: place.photoUrls,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(place.name, style: AppText.heading),
                    const SizedBox(height: 4),
                    Text(
                      '${place.address} - ${place.type}',
                      style: TextStyle(color: context.queueLessColors.muted),
                    ),
                    const SizedBox(height: 20),
                    if (!place.acceptingQueue || place.isFull) ...[
                      HintLine(
                        place.suspended
                            ? strings.text(
                                'This business is not taking customers right now.',
                              )
                            : !place.isOpen
                            ? strings.text(
                                'This place is closed right now. You can join when it opens.',
                              )
                            : strings.text(
                                'The queue is full right now. Please try again later.',
                              ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TicketCard(
                      child: Column(
                        children: [
                          Text(
                            strings.text('Now serving'),
                            style: TextStyle(
                              color: context.queueLessColors.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          QueueNumber(place.nowServing),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _Stat(
                            strings.text('Waiting'),
                            '${place.waitingCount}',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _Stat(
                            strings.text('Est. wait'),
                            '~${place.estimatedMinutes} min',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (place.priorityEnabled)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: vm.priority,
                        onChanged: (v) => vm.setPriority(v ?? false),
                        title: Text(
                          strings.text('Priority: Senior / PWD / Pregnant'),
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    Text(
                      strings.text(
                        'We only keep your name and queue records (RA 10173).',
                      ),
                      style: TextStyle(
                        color: context.queueLessColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          );

    return Scaffold(
      appBar: place == null
          ? AppBar(
              backgroundColor: context.queueLessColors.background,
              surfaceTintColor: Colors.transparent,
            )
          : null,
      body: SafeArea(child: body),
      bottomNavigationBar: place == null
          ? null
          : _JoinAction(place: place, vm: vm),
    );
  }
}

class _JoinAction extends StatelessWidget {
  const _JoinAction({required this.place, required this.vm});

  final PlaceDetailsViewModel vm;
  final Place place;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Material(
      color: context.queueLessColors.background,
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
        child: ListenableBuilder(
          listenable: vm.join,
          builder: (context, _) {
            final strings = AppStrings.of(context);
            final result = vm.join.result;
            final canJoin =
                place.acceptingQueue && !place.isFull && !vm.join.running;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (result is Failure<Ticket>) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      result.error.toString(),
                      style: TextStyle(
                        color: context.queueLessColors.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                FilledButton(
                  onPressed: canJoin
                      ? () async {
                          final nav = Navigator.of(context);
                          HapticFeedback.mediumImpact();
                          await vm.join.execute();

                          final joinResult = vm.join.result;
                          if (joinResult is Ok<Ticket>) {
                            nav.pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => JoinConfirmationScreen(
                                  ticket: joinResult.value,
                                ),
                              ),
                            );
                          }
                        }
                      : null,
                  child: Text(
                    !place.acceptingQueue
                        ? strings.text('Closed')
                        : place.isFull
                        ? strings.text('Queue full')
                        : vm.join.running
                        ? strings.text('Joining...')
                        : strings.text('Join Queue'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.queueLessColors.surfaceRaised,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.queueLessColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.queueLessColors.muted)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.type, required this.photos});

  final String type;
  final List<String> photos;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _ctrl = PageController();
  int _i = 0;

  static const _colors = [
    Color(0xFF1F4FFF),
    Color(0xFF3B6BFF),
    Color(0xFF0B1020),
  ];

  IconData get _icon {
    final t = widget.type.toLowerCase();

    if (t.contains('clinic') ||
        t.contains('hospital') ||
        t.contains('health') ||
        t.contains('dental') ||
        t.contains('pharmacy')) {
      return Icons.local_hospital_outlined;
    }

    if (t.contains('barber') ||
        t.contains('salon') ||
        t.contains('parlor') ||
        t.contains('parlour')) {
      return Icons.content_cut;
    }

    if (t.contains('government') ||
        t.contains('office') ||
        t.contains('hall')) {
      return Icons.account_balance_outlined;
    }

    if (t.contains('restaurant') || t.contains('cafe') || t.contains('food')) {
      return Icons.restaurant_outlined;
    }

    return Icons.storefront_outlined;
  }

  bool get _hasPhotos => widget.photos.isNotEmpty;

  int get _count => _hasPhotos ? widget.photos.length : _colors.length;

  @override
  void didUpdateWidget(covariant _Gallery old) {
    super.didUpdateWidget(old);

    if (_i >= _count) {
      _i = 0;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_ctrl.hasClients) {
          _ctrl.jumpToPage(0);
        }
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      PageView.builder(
        controller: _ctrl,
        itemCount: _count,
        onPageChanged: (i) => setState(() => _i = i),
        itemBuilder: (_, i) => _hasPhotos
            ? PlaceImage(
                widget.photos[i],
                width: 900,
                label: 'Photo ${i + 1} of $_count',
              )
            : Container(
                color: _colors[i],
                child: Center(
                  child: Icon(_icon, size: 56, color: Colors.white54),
                ),
              ),
      ),

      Positioned(
        right: 12,
        top: 12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: context.queueLessColors.overlay,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${_i + 1}/$_count',
            style: TextStyle(
              color: context.queueLessColors.onOverlay,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),

      Positioned(
        bottom: 10,
        left: 0,
        right: 0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _count; i++)
              AnimatedContainer(
                duration: motionDuration(
                  context,
                  const Duration(milliseconds: 200),
                ),
                width: i == _i ? 18 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: i == _i ? Colors.white : Colors.white54,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
