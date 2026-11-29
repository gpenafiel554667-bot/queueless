import 'package:flutter/material.dart';
import '../../data/models/place.dart';
import '../theme/app_theme.dart';
import 'place_image.dart';
import 'ticket_card.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place, required this.onTap});
  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final open = place.acceptingQueue;
    final photo = place.mainPhoto;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE3E7EF)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (photo != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: PlaceImage(photo, width: 200, label: place.name),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(place.name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700)),
                      ),
                      StatusTag(
                        open ? 'Open' : 'Closed',
                        open ? const Color(0xFFE0E8FF) : AppColors.doneBg,
                        open ? const Color(0xFF1B3FCC) : AppColors.doneFg,
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(place.address,
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 14)),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(place.nowServing,
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1)),
                        const SizedBox(width: 16),
                        Text('${place.waitingCount} waiting',
                            style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}