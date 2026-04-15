import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';

/// Accueil carte : position actuelle, style sobre par-dessus la map.
class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen> {
  GoogleMapController? _mapController;
  LatLng? _userLatLng;
  bool _locating = true;
  String? _locationError;

  static const LatLng _fallbackParis = LatLng(48.8566, 2.3522);

  @override
  void initState() {
    super.initState();
    unawaited(_initLocation());
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _locating = false;
            _locationError = permission == LocationPermission.deniedForever
                ? 'Active la localisation dans les réglages pour te voir sur la carte.'
                : 'Sans position, la carte reste centrée sur Paris.';
            _userLatLng = _fallbackParis;
          });
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) {
        return;
      }
      final target = LatLng(position.latitude, position.longitude);
      setState(() {
        _userLatLng = target;
        _locating = false;
        _locationError = null;
      });
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(target, 15.2),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _locating = false;
          _locationError = 'Position indisponible pour l’instant.';
          _userLatLng = _fallbackParis;
        });
      }
    }
  }

  Future<void> _recenter() async {
    setState(() => _locating = true);
    await _initLocation();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final session = Supabase.instance.client.auth.currentSession;
    final greeting = session?.user.userMetadata?['display_name'] as String?;
    final title = greeting != null && greeting.trim().isNotEmpty
        ? 'Salut, ${greeting.trim()}'
        : 'Bienvenue sur N’Sera';

    final target = _userLatLng ?? _fallbackParis;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: target,
              zoom: 14.5,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            compassEnabled: true,
            mapToolbarEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (c) {
              _mapController = c;
              if (_userLatLng != null) {
                c.animateCamera(
                  CameraUpdate.newLatLngZoom(_userLatLng!, 15.2),
                );
              }
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                NseraLayout.space16,
                NseraLayout.space8,
                NseraLayout.space16,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Material(
                    elevation: 2,
                    shadowColor: Colors.black26,
                    surfaceTintColor: scheme.surfaceTint,
                    color: scheme.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NseraLayout.space20,
                        vertical: NseraLayout.space16,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: BrandColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.explore_rounded,
                              color: BrandColors.primary,
                              size: 26,
                            ),
                          ),
                          SizedBox(width: NseraLayout.space16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                SizedBox(height: NseraLayout.space8 / 2),
                                Text(
                                  _locating
                                      ? 'Repérage de ta position…'
                                      : 'Ta position actuelle est affichée sur la carte.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                                ),
                                if (_locationError != null) ...[
                                  SizedBox(height: NseraLayout.space8),
                                  Text(
                                    _locationError!,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: scheme.error,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: NseraLayout.space20,
            bottom: MediaQuery.of(context).padding.bottom + NseraLayout.shellBottomContentInset,
            child: Material(
              elevation: 3,
              shadowColor: Colors.black38,
              color: scheme.primaryContainer,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _locating ? null : _recenter,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: _locating
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: scheme.onPrimaryContainer,
                          ),
                        )
                      : Icon(
                          Icons.my_location_rounded,
                          color: scheme.onPrimaryContainer,
                          size: 26,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
