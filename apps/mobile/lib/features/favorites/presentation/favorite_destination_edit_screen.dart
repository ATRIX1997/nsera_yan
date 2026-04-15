import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/nsera_api_errors.dart';
import '../../../core/sync/sync_service.dart';
import '../../../core/theme/brand_colors.dart';
import '../../trips/presentation/favorites_providers.dart';
import '../domain/favorite_destination.dart';
import 'favorite_destinations_provider.dart';

/// Création (`id` null) ou édition d’une destination favorite.
class FavoriteDestinationEditScreen extends ConsumerStatefulWidget {
  const FavoriteDestinationEditScreen({super.key, this.id, this.initial});

  final String? id;
  final FavoriteDestination? initial;

  @override
  ConsumerState<FavoriteDestinationEditScreen> createState() => _FavoriteDestinationEditScreenState();
}

class _FavoriteDestinationEditScreenState extends ConsumerState<FavoriteDestinationEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  late final TextEditingController _address;
  bool _saving = false;
  bool _loadingRemote = false;
  String? _loadError;

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _name = TextEditingController(text: i?.name ?? '');
    _lat = TextEditingController(text: i != null ? i.lat.toString() : '');
    _lng = TextEditingController(text: i != null ? i.lng.toString() : '');
    _address = TextEditingController(text: i?.addressText ?? '');
    if (_isEdit && i == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadFromApi());
    }
  }

  Future<void> _loadFromApi() async {
    setState(() {
      _loadingRemote = true;
      _loadError = null;
    });
    try {
      final m = await ref.read(nseraApiClientProvider).getFavoriteDestination(widget.id!);
      final d = FavoriteDestination.fromJson(m);
      if (!mounted) {
        return;
      }
      _name.text = d.name;
      _lat.text = d.lat.toString();
      _lng.text = d.lng.toString();
      _address.text = d.addressText ?? '';
    } catch (e) {
      if (mounted) {
        setState(() => _loadError = nseraUserFacingApiError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _loadingRemote = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _lat.dispose();
    _lng.dispose();
    _address.dispose();
    super.dispose();
  }

  double? _parseCoord(String raw, double min, double max) {
    final v = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (v == null) {
      return null;
    }
    if (v < min || v > max) {
      return null;
    }
    return v;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final lat = _parseCoord(_lat.text, -90, 90);
    final lng = _parseCoord(_lng.text, -180, 180);
    if (lat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Latitude invalide (−90 à 90).')),
      );
      return;
    }
    if (lng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Longitude invalide (−180 à 180).')),
      );
      return;
    }

    setState(() => _saving = true);
    final api = ref.read(nseraApiClientProvider);
    final address = _address.text.trim();
    try {
      if (_isEdit) {
        await api.updateFavoriteDestination(
          id: widget.id!,
          name: _name.text.trim(),
          lat: lat,
          lng: lng,
          addressText: address.isEmpty ? null : address,
        );
      } else {
        await api.createFavoriteDestination(
          name: _name.text.trim(),
          lat: lat,
          lng: lng,
          addressText: address.isEmpty ? null : address,
        );
      }
      if (!mounted) {
        return;
      }
      await ref.read(favoriteDestinationsNotifierProvider.notifier).reload();
      await ref.read(syncServiceProvider).runStartupSync();
      ref.invalidate(favoriteDestinationsProvider);
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(nseraUserFacingApiError(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    if (!_isEdit) {
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette destination ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) {
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(nseraApiClientProvider).deleteFavoriteDestination(widget.id!);
      if (!mounted) {
        return;
      }
      await ref.read(favoriteDestinationsNotifierProvider.notifier).reload();
      await ref.read(syncServiceProvider).runStartupSync();
      ref.invalidate(favoriteDestinationsProvider);
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(nseraUserFacingApiError(e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Destination')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loadFromApi,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_loadingRemote) {
      return Scaffold(
        appBar: AppBar(title: const Text('Destination')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifier la destination' : 'Nouvelle destination'),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nom',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Le nom est requis';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lat,
              decoration: const InputDecoration(
                labelText: 'Latitude',
                hintText: 'ex. 48.8566',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Requis';
                }
                if (_parseCoord(v, -90, 90) == null) {
                  return 'Nombre entre −90 et 90';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lng,
              decoration: const InputDecoration(
                labelText: 'Longitude',
                hintText: 'ex. 2.3522',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Requis';
                }
                if (_parseCoord(v, -180, 180) == null) {
                  return 'Nombre entre −180 et 180';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(
                labelText: 'Adresse (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            Text(
              'Astuce : vous pouvez copier latitude et longitude depuis une carte ou un lien partagé.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: BrandColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_isEdit ? 'Enregistrer' : 'Créer'),
            ),
          ],
        ),
      ),
    );
  }
}
