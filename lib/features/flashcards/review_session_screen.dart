import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_controller.dart';
import '../../app/localization/app_strings.dart';
import '../../app/theme/app_theme.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/database/models.dart';
import '../../core/sm2/sm2_engine.dart';
import '../common/mozakra_widgets.dart';

/// Interactive 3D-flip flashcard study session powered by SuperMemo SM-2.
class ReviewSessionScreen extends StatefulWidget {
  const ReviewSessionScreen({
    super.key,
    required this.controller,
    required this.initialCards,
    required this.deckTitle,
  });

  final MozakraController controller;
  final List<FlashcardItem> initialCards;
  final String deckTitle;

  @override
  State<ReviewSessionScreen> createState() => _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends State<ReviewSessionScreen>
    with SingleTickerProviderStateMixin {
  late final List<FlashcardItem> _queue;
  late final AnimationController _flipCtrl;
  late final Animation<double> _flipAnim;

  int _completedCount = 0;
  bool _isBackVisible = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _queue = List<FlashcardItem>.from(widget.initialCards);
    _flipCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.slow,
    );
    _flipAnim = CurvedAnimation(
      parent: _flipCtrl,
      curve: AppMotion.curve,
    );
  }

  @override
  void dispose() {
    _flipCtrl.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_submitting || _queue.isEmpty) return;
    if (_isBackVisible) {
      _flipCtrl.reverse();
    } else {
      _flipCtrl.forward();
    }
    setState(() => _isBackVisible = !_isBackVisible);
  }

  Future<void> _rateCard(Sm2Rating rating) async {
    if (_submitting || _queue.isEmpty) return;
    setState(() => _submitting = true);

    final current = _queue.first;
    final res = await widget.controller.submitReview(current, rating);

    if (!mounted) return;
    _queue.removeAt(0);

    // Re-queue lapsed cards at the end of the session for immediate reinforcement.
    if (rating == Sm2Rating.again) {
      _queue.add(
        FlashcardItem(
          id: current.id,
          deckId: current.deckId,
          front: current.front,
          back: current.back,
          note: current.note,
          easinessFactor: res.easinessFactor,
          repetitions: res.repetitions,
          intervalDays: res.intervalDays,
          lapses: res.lapses,
          dueAt: res.dueAt,
          createdAt: current.createdAt,
          deckTitle: current.deckTitle,
        ),
      );
    } else {
      _completedCount++;
    }

    _flipCtrl.value = 0;
    setState(() {
      _isBackVisible = false;
      _submitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);
    final totalSession = _completedCount + _queue.length;
    final progress = totalSession == 0 ? 1.0 : _completedCount / totalSession;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deckTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpace.x4),
            child: Center(
              child: Text(
                '$_completedCount / $totalSession',
                style: AppTheme.mono(
                  context,
                  fontSize: 13,
                  color: tokens.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ReadableScaffoldBody(
          maxWidth: 560,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpace.x4,
              AppSpace.x2,
              AppSpace.x4,
              AppSpace.x5,
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: tokens.raised,
                    valueColor: AlwaysStoppedAnimation(tokens.accent),
                  ),
                ),
                const SizedBox(height: AppSpace.x5),

                Expanded(
                  child: _queue.isEmpty
                      ? _SessionDoneCard(
                          completedCount: _completedCount,
                          onDone: () => Navigator.of(context).pop(),
                        )
                      : GestureDetector(
                          onTap: _toggleFlip,
                          child: AnimatedBuilder(
                            animation: _flipAnim,
                            builder: (ctx, _) {
                              final angle = _flipAnim.value * math.pi;
                              final showBack = angle > math.pi / 2;
                              final card = _queue.first;

                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0012)
                                  ..rotateY(angle),
                                child: showBack
                                    ? Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.rotationY(math.pi),
                                        child: _CardFace(
                                          badge: strings.answerSide,
                                          mainText: card.back,
                                          subText: card.note.isNotEmpty
                                              ? card.note
                                              : null,
                                          isBack: true,
                                          hintText: null,
                                        ),
                                      )
                                    : _CardFace(
                                        badge: card.deckTitle ??
                                            strings.questionSide,
                                        mainText: card.front,
                                        subText: null,
                                        isBack: false,
                                        hintText: strings.tapToFlip,
                                      ),
                              );
                            },
                          ),
                        ),
                ),

                if (_queue.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.x5),
                  if (!_isBackVisible)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _toggleFlip,
                        child: Text(strings.tapToFlip),
                      ),
                    )
                  else
                    _Sm2RatingBar(
                      card: _queue.first,
                      isArabic: strings.isArabic,
                      onRate: _rateCard,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.badge,
    required this.mainText,
    required this.subText,
    required this.isBack,
    required this.hintText,
  });

  final String badge;
  final String mainText;
  final String? subText;
  final bool isBack;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return PaperCard(
      backgroundColor: isBack ? tokens.raised : tokens.surface,
      borderColor: isBack ? tokens.accent.withValues(alpha: 0.35) : tokens.hairline,
      padding: const EdgeInsetsDirectional.all(AppSpace.x6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpace.x3,
                  vertical: AppSpace.x1,
                ),
                decoration: BoxDecoration(
                  color: isBack ? tokens.accentSoft : tokens.raised,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Text(
                  badge,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isBack ? tokens.accent : tokens.textSecondary,
                      ),
                ),
              ),
              const Spacer(),
              Icon(
                LucideIcons.rotateCcw,
                size: 16,
                color: tokens.textMuted,
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mainText,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    if (subText != null) ...[
                      const SizedBox(height: AppSpace.x4),
                      Divider(color: tokens.hairline),
                      const SizedBox(height: AppSpace.x3),
                      Text(
                        subText!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: tokens.textSecondary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (hintText != null)
            Text(
              hintText!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _Sm2RatingBar extends StatelessWidget {
  const _Sm2RatingBar({
    required this.card,
    required this.isArabic,
    required this.onRate,
  });

  final FlashcardItem card;
  final bool isArabic;
  final ValueChanged<Sm2Rating> onRate;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);

    final options = [
      (Sm2Rating.again, strings.rateAgain, tokens.negative),
      (Sm2Rating.hard, strings.rateHard, tokens.warning),
      (Sm2Rating.good, strings.rateGood, tokens.accent),
      (Sm2Rating.easy, strings.rateEasy, tokens.positive),
    ];

    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpace.x2),
          Expanded(
            child: _RatingTileButton(
              label: options[i].$2,
              interval: Sm2Engine.previewLabel(
                easinessFactor: card.easinessFactor,
                repetitions: card.repetitions,
                intervalDays: card.intervalDays,
                lapses: card.lapses,
                rating: options[i].$1,
                isArabic: isArabic,
              ),
              accentColor: options[i].$3,
              onTap: () => onRate(options[i].$1),
            ),
          ),
        ],
      ],
    );
  }
}

class _RatingTileButton extends StatelessWidget {
  const _RatingTileButton({
    required this.label,
    required this.interval,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final String interval;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    return Material(
      color: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.x2,
              vertical: AppSpace.x2,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  interval,
                  style: AppTheme.mono(
                    context,
                    fontSize: 11,
                    color: tokens.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionDoneCard extends StatelessWidget {
  const _SessionDoneCard({
    required this.completedCount,
    required this.onDone,
  });

  final int completedCount;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final tokens = AppSurfaceTokens.of(context);
    final strings = AppStrings.of(context);
    return Center(
      child: PaperCard(
        padding: const EdgeInsetsDirectional.all(AppSpace.x6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.check, size: 40, color: tokens.positive),
            const SizedBox(height: AppSpace.x3),
            Text(
              strings.sessionComplete,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpace.x2),
            Text(
              '$completedCount ${strings.cardsUnit}',
              style: AppTheme.mono(
                context,
                fontSize: 22,
                color: tokens.accent,
              ),
            ),
            const SizedBox(height: AppSpace.x2),
            Text(
              strings.sessionCompleteSub,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpace.x5),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onDone,
                child: Text(strings.backToDecks),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

