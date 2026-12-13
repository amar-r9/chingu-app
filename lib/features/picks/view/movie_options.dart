import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/buttons.dart';
import '../../../common/widgets/cards.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../data/pick_models.dart';

/// Screen 07: real films side by side, each with Details. Tapping a film
/// picks it.
class MovieOptions extends StatelessWidget {
  const MovieOptions({super.key, required this.movies, required this.onPick});

  final List<Movie> movies;
  final ValueChanged<Movie> onPick;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final m in movies) ...[
        Semantics(
          button: true,
          label: 'Pick ${m.title}',
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onPick(m),
            child: SideImageCard(
              image: m.posterUrl ?? 'assets/images/movie_keyart.png',
              title: m.title,
              detail: [?m.detail, if (m.where != null) m.where!].join('\n'),
              linkAction: 'Details',
              onLink: () => showMovieDetails(context, m, onPick),
            ),
          ),
        ),
        gap12,
      ],
    ],
  );
}

Future<void> showMovieDetails(
  BuildContext context,
  Movie m,
  ValueChanged<Movie> onPick,
) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (sheet) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 84,
                  height: 120,
                  child: cardImage(
                    m.posterUrl ?? 'assets/images/movie_keyart.png',
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.title,
                      style: AppText.cardTitle.copyWith(fontSize: 19),
                    ),
                    if (m.facts.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(m.facts, style: AppText.meta),
                    ],
                    if (m.detail != null) ...[
                      const SizedBox(height: 6),
                      Text(m.detail!, style: AppText.cardDescription),
                    ],
                    if (m.where != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Where: ${m.where}',
                        style: AppText.cardDescription.copyWith(
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (m.overview != null) ...[
            const SizedBox(height: 14),
            Text(m.overview!, style: AppText.body),
          ],
          if (m.reason != null) ...[
            const SizedBox(height: 10),
            Text('Why: ${m.reason}', style: AppText.cardDescription),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              if (m.url != null) ...[
                Expanded(
                  child: SecondaryButton(
                    label: 'More info',
                    onPressed: () => launchUrl(
                      Uri.parse(m.url!),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: PrimaryButton(
                  label: 'Pick this one',
                  onPressed: () {
                    Navigator.pop(sheet);
                    onPick(m);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ),
);
