
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/result.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/ticket_card.dart';
import '../../core/widgets/place_image.dart';
import '../../data/models/ticket.dart';
import '../../data/repositories/place_repository.dart';
import '../../data/repositories/queue_repository.dart';
import 'join_confirmation_screen.dart';
import 'place_details_view_model.dart';
import 'package:flutter/services.dart';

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
    final vm = context.watch<PlaceDetailsViewModel>();
    final place = vm.place;

    Widget body;

    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.error != null) {
      body = EmptyState(
        title: 'Something went wrong',
        message: vm.error!,
      );
    } else if (place == null) {
      body = const EmptyState(
        title: 'Place not found',
        message: 'This place may have been removed.',
      );
    } else {
      body = Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              children: [
                _Gallery(
                  type: place.type,
                  photos: place.photoUrls,
                ),
                const SizedBox(height: 16),
                Text(
                  place.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${place.address} - ${place.type}',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 16),

                if (!place.acceptingQueue || place.isFull) ...[
                  HintLine(
                    place.suspended
                        ? 'This business is not taking customers right now.'
                        : !place.isOpen
                            ? 'This place is closed right now. You can join when it opens.'
                            : 'The queue is full right now. Please try again later.',
                  ),
                  const SizedBox(height: 16),
                ],

                TicketCard(
                  child: Column(
                    children: [
                      const Text(
                        'Now serving',
                        style: TextStyle(color: AppColors.muted),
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
                        'Waiting',
                        '${place.waitingCount}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Stat(
                        'Est. wait',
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
                    title: const Text(
                      'Priority: Senior / PWD / Pregnant',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),

                const Text(
                  'We only keep your name and queue records (RA 10173).',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ListenableBuilder(
              listenable: vm.join,
              builder: (context, _) {
                final r = vm.join.result;

                final canJoin =
                    place.acceptingQueue && !place.isFull && !vm.join.running;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (r is Failure<Ticket>)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          r.error.toString(),
                          style: const TextStyle(
                            color: AppColors.skippedFg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                    FilledButton(
                      onPressed: canJoin
                          ? () async {
                              final nav = Navigator.of(context);
                              HapticFeedback.mediumImpact();
                              await vm.join.execute();

                              final res = vm.join.result;

                              if (res is Ok<Ticket>) {
                                nav.pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => JoinConfirmationScreen(
                                      ticket: res.value,
                                    ),
                                  ),
                                );
                              }
                            }
                          : null,
                      child: Text(
                        !place.acceptingQueue
                            ? 'Closed'
                            : place.isFull
                                ? 'Queue full'
                                : (vm.join.running
                                    ? 'Joining...'
                                    : 'Join Queue'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(child: body),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE3E7EF),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class _Gallery extends StatefulWidget {
  const _Gallery({
    required this.type,
    required this.photos,
  });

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

    if (t.contains('restaurant') ||
        t.contains('cafe') ||
        t.contains('food')) {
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
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 160,
          child: Stack(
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
                          child: Icon(
                            _icon,
                            size: 56,
                            color: Colors.white54,
                          ),
                        ),
                      ),
              ),

              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_i + 1}/$_count',
                    style: const TextStyle(
                      color: Colors.white,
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
                        duration: const Duration(milliseconds: 200),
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
          ),
        ),
      );
}
