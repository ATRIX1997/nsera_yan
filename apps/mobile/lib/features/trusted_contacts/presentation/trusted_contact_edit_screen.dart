import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/nsera_api_errors.dart';
import '../../../core/sync/sync_service.dart';
import '../../../core/theme/brand_colors.dart';
import '../domain/trusted_contact.dart';
import 'trusted_contacts_provider.dart';

final _e164 = RegExp(r'^\+[1-9]\d{1,14}$');

class TrustedContactEditScreen extends ConsumerStatefulWidget {
  const TrustedContactEditScreen({super.key, this.id, this.initial});

  final String? id;
  final TrustedContact? initial;

  @override
  ConsumerState<TrustedContactEditScreen> createState() => _TrustedContactEditScreenState();
}

class _TrustedContactEditScreenState extends ConsumerState<TrustedContactEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late TrustedContactChannel _channel;
  bool _saving = false;
  bool _loadingRemote = false;
  String? _loadError;

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _name = TextEditingController(text: i?.name ?? '');
    _phone = TextEditingController(text: i?.phoneE164 ?? '');
    _channel = i?.channel ?? TrustedContactChannel.sms;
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
      final m = await ref.read(nseraApiClientProvider).getTrustedContact(widget.id!);
      final c = TrustedContact.fromJson(m);
      if (!mounted) {
        return;
      }
      _name.text = c.name;
      _phone.text = c.phoneE164;
      setState(() => _channel = c.channel);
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
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final phone = _phone.text.trim();
    if (!_e164.hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Numéro au format E.164 requis (ex. +33612345678).'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final api = ref.read(nseraApiClientProvider);
    try {
      if (_isEdit) {
        await api.updateTrustedContact(
          id: widget.id!,
          name: _name.text.trim(),
          phoneE164: phone,
          channel: _channel.apiValue,
        );
      } else {
        await api.createTrustedContact(
          name: _name.text.trim(),
          phoneE164: phone,
          channel: _channel.apiValue,
        );
      }
      if (!mounted) {
        return;
      }
      await ref.read(trustedContactsNotifierProvider.notifier).reload();
      await ref.read(syncServiceProvider).runStartupSync();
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
        title: const Text('Supprimer ce contact ?'),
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
      await ref.read(nseraApiClientProvider).deleteTrustedContact(widget.id!);
      if (!mounted) {
        return;
      }
      await ref.read(trustedContactsNotifierProvider.notifier).reload();
      await ref.read(syncServiceProvider).runStartupSync();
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
        appBar: AppBar(title: const Text('Contact')),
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
        appBar: AppBar(title: const Text('Contact')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifier le contact' : 'Nouveau contact'),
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
            Text(
              'Assurez-vous que cette personne a accepté d’être sollicitée par N’Sera dans ce contexte.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nom',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Le nom est requis';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone (E.164)',
                hintText: '+33612345678',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              autocorrect: false,
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) {
                  return 'Requis';
                }
                if (!_e164.hasMatch(t)) {
                  return 'Format + puis indicatif (ex. +33…)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TrustedContactChannel>(
              // ignore: deprecated_member_use — contrôle explicite du canal (vs initialValue figé).
              value: _channel,
              decoration: const InputDecoration(
                labelText: 'Canal de contact',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: TrustedContactChannel.sms, child: Text('SMS')),
                DropdownMenuItem(value: TrustedContactChannel.whatsapp, child: Text('WhatsApp')),
                DropdownMenuItem(value: TrustedContactChannel.call, child: Text('Appel')),
              ],
              onChanged: _saving
                  ? null
                  : (v) {
                      if (v != null) {
                        setState(() => _channel = v);
                      }
                    },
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
