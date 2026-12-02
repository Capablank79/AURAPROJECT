import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_providers.dart';
import '../../binder/presentation/widgets/create_binder_sheet.dart';
import '../../binder/providers/binder_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLoggedIn = ref.watch(authStateProvider) != null;

    return Scaffold(
      body: AuraBackdrop(
        child: SafeArea(
          child: isLoggedIn
              ? Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: CreateBinderForm(
                        repository: ref.read(binderRepositoryProvider),
                        submitLabel: l10n.createFreeBinderButton,
                        onCreated: () async {
                          await ref
                              .read(sharedPreferencesProvider)
                              .setBool(onboardingCompleteKey, true);
                          ref.invalidate(bindersProvider);
                          if (context.mounted) {
                            context.go('/home');
                          }
                        },
                      ),
                    ),
                  ),
                )
              : _LanguageStep(
                  onContinue: () => context.go('/auth'),
                ),
        ),
      ),
    );
  }
}

class _LanguageStep extends ConsumerWidget {
  const _LanguageStep({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(appLocaleProvider);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AuraSigilLogo(size: 68)),
              const SizedBox(height: 10),
              const Center(child: AuraWordmark(fontSize: 28)),
              const SizedBox(height: 8),
              Text(
                l10n.welcomeTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.welcomeSubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AuraColors.mutedText,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.selectLanguage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AuraColors.champagneGold,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 10),
              for (final code in AppConstants.supportedLanguageCodes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _LanguageOptionCard(
                    code: code,
                    selected: currentLocale.languageCode == code,
                    onTap: () => ref
                        .read(appLocaleProvider.notifier)
                        .setLocale(Locale(code)),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onContinue,
                child: Text(l10n.continueButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (nativeName, subtitle) = switch (code) {
      'es' => ('Español', 'ES · Latam / España'),
      'en' => ('English', 'EN · International'),
      'pt' => ('Português', 'PT · Brasil / Portugal'),
      'ja' => ('日本語', 'JA · 日本'),
      _ => ('English', code.toUpperCase()),
    };

    return Material(
      color: selected
          ? AuraColors.champagneGold.withValues(alpha: 0.12)
          : AuraColors.smokedCharcoal.withValues(alpha: 0.72),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected
              ? AuraColors.champagneGold
              : AuraColors.champagneGold.withValues(alpha: 0.16),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nativeName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AuraColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected
                    ? AuraColors.champagneGold
                    : AuraColors.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
