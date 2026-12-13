import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../core/di/di.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../data/place_lookup.dart';
import '../store/place_store.dart';

/// Settings row: "Your city", for shows and events nearby.
class PlaceTile extends StatefulWidget {
  const PlaceTile({super.key});

  @override
  State<PlaceTile> createState() => _PlaceTileState();
}

class _PlaceTileState extends State<PlaceTile> {
  final store = getIt<PlaceStore>();

  @override
  void initState() {
    super.initState();
    if (!store.loaded) store.load();
  }

  Future<void> _edit() async {
    final result = await showDialog<String?>(
      context: context,
      builder: (_) => _PlaceDialog(initial: store.city ?? ''),
    );
    if (result == null || !mounted) return;
    try {
      await store.save(result);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            store.city == null
                ? 'City cleared.'
                : 'Got it. I’ll look for things near ${store.city}.',
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (_) => ListTile(
      minTileHeight: 52,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: const Icon(
        Icons.location_city_rounded,
        color: AppColors.secondaryText,
      ),
      title: Text('Your city', style: AppText.body.copyWith(fontSize: 16)),
      subtitle: Text(
        store.city == null
            ? 'For shows and events nearby. Never tracked.'
            : '${store.city} · for shows and events nearby',
        style: AppText.meta,
      ),
      trailing: store.busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.chevron_right_rounded),
      onTap: store.busy ? null : _edit,
    ),
  );
}

/// Type a city, or look it up once. Returns the city ('' clears), or null
/// when cancelled.
class _PlaceDialog extends StatefulWidget {
  const _PlaceDialog({required this.initial});
  final String initial;

  @override
  State<_PlaceDialog> createState() => _PlaceDialogState();
}

class _PlaceDialogState extends State<_PlaceDialog> {
  late final _c = TextEditingController(text: widget.initial);
  bool _looking = false;
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    setState(() {
      _looking = true;
      _error = null;
    });
    try {
      final city = await getIt<PlaceStore>().lookupOnce();
      _c.text = city;
    } on PlaceLookupException catch (e) {
      _error = switch (e.reason) {
        LookupFailure.off =>
          'Location is off on this phone. Type your city instead.',
        LookupFailure.denied => 'No problem. Type your city instead.',
        LookupFailure.notFound => 'I couldn’t tell the city. Please type it.',
      };
    } finally {
      if (mounted) setState(() => _looking = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: AppColors.white,
    title: Text('Your city', style: AppText.cardTitle.copyWith(fontSize: 18)),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'I use it only to find shows and events nearby. I never track where you are.',
          style: AppText.cardDescription,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _c,
          autofocus: widget.initial.isEmpty,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'e.g. Hyderabad',
            counterText: '',
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _looking ? null : _lookup,
          icon: _looking
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location_rounded, size: 18),
          label: const Text('Use my location once'),
        ),
        if (_error != null)
          Text(_error!, style: AppText.meta.copyWith(color: AppColors.crimson)),
      ],
    ),
    actions: [
      if (widget.initial.isNotEmpty)
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: const Text('Clear'),
        ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, _c.text.trim()),
        child: const Text('Save', style: TextStyle(color: AppColors.crimson)),
      ),
    ],
  );
}
