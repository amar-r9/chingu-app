import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/widgets/back_button.dart';
import '../../../common/widgets/bubbles.dart';
import '../../../common/widgets/buttons.dart';
import '../../../common/widgets/cards.dart';
import '../../../common/widgets/chat_scaffold.dart';
import '../../../core/animation/chingu_animation.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';

class PreviewInfo {
  const PreviewInfo(this.id, this.title);
  final String id;
  final String title;
}

const previewScreens = [
  PreviewInfo('06', 'Movie invitation'),
  PreviewInfo('07', 'Movie options'),
  PreviewInfo('08', 'Movie feedback and memory consent'),
  PreviewInfo('09', 'Calendar choice'),
  PreviewInfo('10', 'Calendar access review'),
  PreviewInfo('11', 'Availability window'),
  PreviewInfo('12', 'Walk idea'),
  PreviewInfo('13', 'Dinner suggestion'),
  PreviewInfo('14', 'Grocery app choice'),
  PreviewInfo('15', 'Order review handoff'),
];

/// One of screens 06-15, recreated natively with the spec's sample copy.
class PreviewScreenPage extends StatelessWidget {
  const PreviewScreenPage({super.key, required this.id});

  final String id;

  void _next(BuildContext context, String next) =>
      context.pushReplacement(AppRoutes.previewScreen(next));

  void _soon(
    BuildContext context, [
    String text = 'Preview only. This arrives in a later phase.',
  ]) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    var status = 'Here with you';
    var animation = ChinguAnimation.idleBlink;
    List<Widget> children;

    switch (id) {
      case '06':
        animation = ChinguAnimation.movieNight;
        children = [
          const UserBubble('I’m free after seven tonight. Any ideas?'),
          gap12,
          const AssistantBubble(
            'A movie night sounds fun. Want a clever mystery with a little humor?',
          ),
          gap12,
          SideImageCard(
            image: 'assets/images/cinema.png',
            title: 'A low-key movie night',
            detail: 'At home · no rush',
            extra: 'I can find a few picks.',
            action: 'Show me picks',
            onAction: () => _next(context, '07'),
          ),
        ];
      case '07':
        animation = ChinguAnimation.movieNight;
        children = [
          const AssistantBubble(
            'I found two lighter mysteries with a little humor.',
          ),
          gap12,
          InkWell(
            onTap: () => _next(context, '08'),
            child: const SideImageCard(
              image: 'assets/images/movie_keyart.png',
              title: 'See How They Run',
              detail: 'Mystery-comedy · playful whodunit',
              linkAction: 'Details',
            ),
          ),
          gap12,
          InkWell(
            onTap: () => _next(context, '08'),
            child: const SideImageCard(
              image: 'assets/images/cinema.png',
              title: 'Knives Out',
              detail: 'Mystery · sharp humor · ensemble cast',
              linkAction: 'Details',
            ),
          ),
          gap12,
          const HintText(
            'Which one feels right? I can check availability after you choose.',
          ),
        ];
      case '08':
        animation = ChinguAnimation.memorySaved;
        children = [
          const UserBubble(
            'See How They Run was a fun pick. The humor was perfect.',
          ),
          gap12,
          const AssistantBubble(
            'Want me to remember that you like witty mysteries that aren’t too dark for next time?',
          ),
          gap12,
          const UserBubble('Yes, remember that.'),
          gap12,
          const AssistantBubble(
            'Got it. I’ll remember that for future movie picks. You can edit or forget it anytime.',
          ),
          gap24,
          SecondaryButton(
            label: 'Next: calendar',
            onPressed: () => _next(context, '09'),
          ),
        ];
      case '09':
        animation = ChinguAnimation.planningAMeetup;
        children = [
          const AssistantBubble(
            'Want me to help find time for plans? I’ll show you the exact calendar access first—no email connection.',
          ),
          const SizedBox(height: 20),
          const Eyebrow('Choose a calendar'),
          ProviderRow(
            mark: const ProviderMark.calendar(),
            title: 'Google Calendar',
            detail: 'Dedicated free/busy scope',
            onTap: () => _next(context, '10'),
          ),
          gap12,
          ProviderRow(
            mark: const ProviderMark.outlook(),
            title: 'Microsoft Outlook',
            detail: 'Work accounts · review exact scope',
            onTap: () => _soon(context),
          ),
          gap16,
          const HintText(
            'Before connecting, you’ll review the exact permission.',
          ),
          gap24,
          SecondaryButton(label: 'Maybe later', onPressed: () => context.pop()),
        ];
      case '10':
        animation = ChinguAnimation.planningAMeetup;
        status = 'Waiting on you';
        children = [
          const AssistantBubble(
            'Google’s free/busy permission lets me check when you’re available. It doesn’t connect your email or reveal event descriptions.',
          ),
          gap12,
          ChinguCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const ProviderMark.calendar(),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Google Calendar',
                          style: AppText.cardTitle.copyWith(fontSize: 17),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Permission review',
                          style: AppText.cardDescription,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 8),
                const CheckRow('See when you’re busy or free'),
                const CheckRow('No event titles or descriptions'),
                const CheckRow('No calendar edits or invitations'),
                const CheckRow('No email access'),
                const SizedBox(height: 12),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Review in Google',
            onPressed: () => _next(context, '11'),
          ),
          gap12,
          const Center(child: HintText('You can cancel before approving.')),
        ];
      case '11':
        status = 'Connected · free/busy';
        animation = ChinguAnimation.permissionConnected;
        children = [
          const AssistantBubble(
            'All set. I can see free/busy only. Tomorrow you have a clear 90-minute window after 6:30.',
          ),
          gap12,
          ProviderRow(
            mark: const ProviderMark.calendar(),
            title: 'Connected',
            detail: 'Availability only · Manage anytime',
            onTap: () => _soon(context),
          ),
          gap16,
          ChinguCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TOMORROW · YOUR CALENDAR', style: AppText.eyebrow),
                const SizedBox(height: 14),
                Text(
                  '6:30–8:00 pm',
                  style: AppText.cardTitle.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.assistantBubble,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.crimson,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Open window',
                        style: AppText.meta.copyWith(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Suggest something for then',
            onPressed: () => _next(context, '12'),
          ),
        ];
      case '12':
        animation = ChinguAnimation.eveningWalk;
        children = [
          const AssistantBubble(
            'Tomorrow’s open hour could be nice for an easy walk after work. Want a simple no-rush plan?',
          ),
          gap12,
          const TopImageCard(
            image: 'assets/images/evening_walk.png',
            title: 'A slower evening',
            detail: '30-minute walk · tea after',
          ),
          gap16,
          const HintText('No route or calendar event until you ask.'),
          gap12,
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Let’s do it',
                  onPressed: () => _next(context, '13'),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: SecondaryButton(
                  label: 'Maybe later',
                  onPressed: () => context.pop(),
                ),
              ),
            ],
          ),
        ];
      case '13':
        animation = ChinguAnimation.cookingWithMusic;
        children = [
          const UserBubble('Thai for dinner, but nothing too spicy.'),
          gap12,
          const AssistantBubble(
            'Basil chicken with rice could fit. Want to make it at home?',
          ),
          gap12,
          const TopImageCard(
            image: 'assets/images/thai_food.png',
            title: 'Thai basil chicken bowl',
            detail: 'Mild-spice version · rice and egg',
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Make a grocery list',
                  onPressed: () => _next(context, '14'),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: SecondaryButton(
                  label: 'Another idea',
                  onPressed: () => _soon(context),
                ),
              ),
            ],
          ),
        ];
      case '14':
        animation = ChinguAnimation.groceryShopping;
        status = 'List ready';
        children = [
          const AssistantBubble(
            'Here’s the short list for that dinner. Want me to hand it to a delivery app so you can review it there?',
          ),
          gap12,
          ChinguCard(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 337 / 84,
                    child: Image.asset(
                      'assets/images/groceries.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 10, 8, 6),
                  child: Column(
                    children: [
                      DotRow('Chicken breast · 500 g'),
                      DotRow('Jasmine rice · 500 g'),
                      DotRow('Thai basil · 1 bunch'),
                      DotRow('Eggs · 2'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Eyebrow('Choose an app to review the list'),
          Row(
            children: [
              Expanded(
                child: ProviderRow(
                  compact: true,
                  mark: const ProviderMark.zepto(),
                  title: 'Zepto',
                  detail: 'Open to review',
                  onTap: () => _next(context, '15'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ProviderRow(
                  compact: true,
                  mark: const ProviderMark.blinkit(),
                  title: 'Blinkit',
                  detail: 'Open to review',
                  onTap: () => _soon(context),
                ),
              ),
            ],
          ),
          gap12,
          const HintText('App handoff only; no order history requested.'),
        ];
      case '15':
        animation = ChinguAnimation.groceryShopping;
        status = 'Waiting for your review';
        children = [
          const AssistantBubble(
            'I’ve prepared the Zepto list. Nothing has been ordered; you’ll review items and fees in Zepto before checkout.',
          ),
          gap12,
          ChinguCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const ProviderMark.zepto(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Zepto handoff', style: AppText.cardTitle),
                          const SizedBox(height: 2),
                          Text(
                            'Ready for your review',
                            style: AppText.cardDescription,
                          ),
                        ],
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/order_ingredients.png',
                        width: 56,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 6),
                for (final (item, price) in const [
                  ('Chicken breast · 500 g', '₹205 est.'),
                  ('Jasmine rice · 500 g', '₹95 est.'),
                  ('Basil + eggs', '₹90 est.'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(item, style: AppText.body)),
                        Text(
                          price,
                          style: AppText.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Estimated items',
                        style: AppText.cardDescription.copyWith(fontSize: 14),
                      ),
                    ),
                    Text(
                      '₹390',
                      style: AppText.cardTitle.copyWith(
                        color: AppColors.crimson,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Delivery fees and final total appear in Zepto.',
                  style: AppText.meta.copyWith(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Open Zepto to review',
            onPressed: () => launchUrl(
              Uri.parse('https://www.zeptonow.com/'),
              mode: LaunchMode.externalApplication,
            ),
          ),
          gap12,
          const Center(child: HintText('You’ll place the order in Zepto.')),
        ];
      default:
        children = [const AssistantBubble('This preview doesn’t exist.')];
    }

    return ChatScaffold(
      animation: animation,
      status: status,
      onAnimationDone: () {},
      headerLeading: const ChinguBackButton(),
      onSend: (_) =>
          _soon(context, 'This is a preview. Chat from the main screen.'),
      onAttach: () => _soon(context),
      children: children,
    );
  }
}
