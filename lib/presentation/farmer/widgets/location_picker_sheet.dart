import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/distance_utils.dart';
import '../../providers/app_providers.dart';

class LocationPickerSheet extends ConsumerStatefulWidget {
  const LocationPickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const LocationPickerSheet(),
    );
  }

  @override
  ConsumerState<LocationPickerSheet> createState() =>
      _LocationPickerSheetState();
}

class _LocationPickerSheetState extends ConsumerState<LocationPickerSheet> {
  final TextEditingController _customVillageCtrl = TextEditingController();
  bool _detectingGps = false;
  String? _statusNote;

  @override
  void dispose() {
    _customVillageCtrl.dispose();
    super.dispose();
  }

  Future<void> _detectViaGps() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _detectingGps = true;
      _statusNote = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location service disabled');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permission denied');
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );

      // Map GPS coordinates to closest known taluka label + exact lat/lng
      var closest = AppConstants.presetLocations.first;
      var bestDist = double.infinity;
      for (final preset in AppConstants.presetLocations) {
        final d = DistanceUtils.calculateKm(
          fromLat: pos.latitude,
          fromLng: pos.longitude,
          toLat: preset.latitude,
          toLng: preset.longitude,
        );
        if (d < bestDist) {
          bestDist = d;
          closest = preset;
        }
      }

      final label = bestDist < 25
          ? closest.name
          : 'GPS (${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)})';

      ref.read(sessionProvider.notifier).updateLocation(
            name: label,
            latitude: pos.latitude,
            longitude: pos.longitude,
          );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.gpsDetected}: $label')),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _statusNote = l10n.gpsPermissionDenied;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _detectingGps = false);
      }
    }
  }

  void _selectPreset(PresetLocation loc) {
    ref.read(sessionProvider.notifier).updateLocation(
          name: loc.name,
          latitude: loc.latitude,
          longitude: loc.longitude,
        );
    Navigator.of(context).pop();
  }

  void _applyCustomVillage() {
    final text = _customVillageCtrl.text.trim();
    if (text.isEmpty) return;
    final current = ref.read(sessionProvider);
    ref.read(sessionProvider.notifier).updateLocation(
          name: text,
          latitude: current.latitude,
          longitude: current.longitude,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.yourLocation,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _detectingGps ? null : _detectViaGps,
                icon: _detectingGps
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.my_location_rounded),
                label: Text(l10n.detectGps),
              ),
              if (_statusNote != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.amberLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusNote!,
                    style: const TextStyle(
                      color: AppColors.amberDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                l10n.selectVillage,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.presetLocations.map((loc) {
                  final selected = session.locationName == loc.name;
                  return ChoiceChip(
                    label: Text(loc.name),
                    selected: selected,
                    onSelected: (_) => _selectPreset(loc),
                    avatar: Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: selected ? Colors.white : AppColors.primaryGreen,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customVillageCtrl,
                      decoration: InputDecoration(
                        hintText: l10n.customVillageHint,
                        prefixIcon: const Icon(
                          Icons.edit_location_alt_outlined,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _applyCustomVillage,
                    child: Text(l10n.useThisLocation),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
