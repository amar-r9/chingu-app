import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/buttons.dart';
import '../../../common/widgets/cards.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../data/pick_models.dart';

enum _Step { idea, list, handoff }

/// Screens 13-15: a dinner idea, then its grocery list, then a handoff to a
/// delivery app. Chingu never orders: the user adds items and checks out in
/// the app they pick.
class RecipeCard extends StatefulWidget {
  const RecipeCard({super.key, required this.recipe, required this.onAnother});

  final Recipe recipe;
  final VoidCallback onAnother;

  @override
  State<RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<RecipeCard> {
  var _step = _Step.idea;
  late final _have = <String>{}; // items the user already has
  GroceryApp? _app;

  Recipe get r => widget.recipe;
  List<Ingredient> get _toBuy =>
      r.ingredients.where((i) => !_have.contains(i.name)).toList();

  Future<void> _open(GroceryApp app, String item) =>
      launchUrl(app.search(item), mode: LaunchMode.externalApplication);

  Future<void> _handoff(GroceryApp app) async {
    setState(() {
      _app = app;
      _step = _Step.handoff;
    });
    await Clipboard.setData(
      ClipboardData(text: _toBuy.map((i) => i.label).join('\n')),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TopImageCard(
        image: r.imageUrl ?? 'assets/images/thai_food.png',
        title: r.title,
        detail: r.facts,
      ),
      const SizedBox(height: 16),
      ...switch (_step) {
        _Step.idea => [
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Make a grocery list',
                  onPressed: r.ingredients.isEmpty
                      ? null
                      : () => setState(() => _step = _Step.list),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: SecondaryButton(
                  label: 'Another idea',
                  onPressed: widget.onAnother,
                ),
              ),
            ],
          ),
        ],
        _Step.list => _list(),
        _Step.handoff => _handoffCard(),
      },
    ],
  );

  List<Widget> _list() => [
    ChinguCard(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
            child: Text(
              'SHORT LIST · UNTICK WHAT YOU HAVE',
              style: AppText.eyebrow,
            ),
          ),
          for (final i in r.ingredients)
            CheckboxListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.crimson,
              value: !_have.contains(i.name),
              title: Text(i.label, style: AppText.body),
              onChanged: (v) => setState(
                () => v == true ? _have.remove(i.name) : _have.add(i.name),
              ),
            ),
        ],
      ),
    ),
    const SizedBox(height: 20),
    const Eyebrow('Choose an app to review the list'),
    for (final pair in [
      GroceryApp.values.sublist(0, 2),
      GroceryApp.values.sublist(2, 4),
    ]) ...[
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _appRow(pair[0])),
            const SizedBox(width: 8),
            Expanded(child: _appRow(pair[1])),
          ],
        ),
      ),
      const SizedBox(height: 8),
    ],
    gap12,
    const HintText(
      'App handoff only. Nothing is ordered, and no order history is read.',
    ),
  ];

  Widget _appRow(GroceryApp app) => ProviderRow(
    compact: true,
    mark: switch (app) {
      GroceryApp.zepto => const ProviderMark.zepto(),
      GroceryApp.blinkit => const ProviderMark.blinkit(),
      GroceryApp.bigbasket => const ProviderMark.bigbasket(),
      GroceryApp.instamart => const ProviderMark.instamart(),
    },
    title: app.label,
    detail: 'Open to review',
    onTap: _toBuy.isEmpty ? null : () => _handoff(app),
  );

  List<Widget> _handoffCard() {
    final app = _app!;
    return [
      ChinguCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${app.label.toUpperCase()} HANDOFF', style: AppText.eyebrow),
            const SizedBox(height: 6),
            Text(
              'Your list is copied. Tap an item to find it in ${app.label}.',
              style: AppText.cardDescription,
            ),
            const SizedBox(height: 8),
            for (final i in _toBuy)
              InkWell(
                onTap: () => _open(app, i.name),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Expanded(child: Text(i.label, style: AppText.body)),
                      const Icon(
                        Icons.open_in_new_rounded,
                        size: 16,
                        color: AppColors.crimson,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      PrimaryButton(
        label: 'Open ${app.label} to review',
        onPressed: () => _open(app, _toBuy.first.name),
      ),
      gap12,
      HintText('You’ll add items and place the order in ${app.label}.'),
      TextButton(
        onPressed: () => setState(() => _step = _Step.list),
        child: Text(
          'Choose another app',
          style: AppText.button.copyWith(color: AppColors.secondaryText),
        ),
      ),
    ];
  }
}
