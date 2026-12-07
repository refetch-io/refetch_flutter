import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/analytics_providers.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_scroll.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inset_section.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/submit_repository.dart';
import '../../../core/theme/app_icons.dart';

/// Share a story, as on refetch.io: a link and a title, plus an optional note
/// that becomes the first comment of the discussion.
class SubmitScreen extends ConsumerStatefulWidget {
  const SubmitScreen({super.key});

  @override
  ConsumerState<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends ConsumerState<SubmitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _url = TextEditingController();
  final _note = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final analytics = ref.read(analyticsProvider);
    try {
      final id = await ref
          .read(submitRepositoryProvider)
          .submit(
            title: _title.text.trim(),
            url: _url.text.trim(),
            comment: _note.text.trim(),
          );
      analytics.track(
        AnalyticsEvents.storySubmitted,
        props: {'has_note': _note.text.trim().isNotEmpty},
      );
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Shared. It reaches the front page once it has been reviewed.',
          ),
        ),
      );
      _formKey.currentState?.reset();
      for (final field in [_title, _url, _note]) {
        field.clear();
      }
      router.go('/thread/$id');
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            messageForError(error, fallback: 'Could not share your story.'),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    if (user == null) {
      return AdaptivePage(
        title: 'Share a story',
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: AppIcons.of(context).compose,
              title: 'Share a story',
              message: 'Sign in to share links with the community.',
              action: FilledButton(
                onPressed: () => context.push('/signin'),
                child: const Text('Sign in'),
              ),
            ),
          ),
        ],
      );
    }

    return AdaptivePage(
      title: 'Share a story',
      slivers: [
        SliverPadding(
          padding: readingPadding(
            context,
            top: AppSpace.xxs,
            gutter: AppSpace.xl,
          ),
          sliver: SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Links to articles, launches and projects worth a builder’s time.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.colors.labelSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  LabeledField(
                    label: 'Link',
                    child: TextFormField(
                      controller: _url,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(hintText: 'https://'),
                      validator: (v) {
                        final value = v?.trim() ?? '';
                        final uri = Uri.tryParse(value);
                        final ok =
                            uri != null &&
                            (uri.scheme == 'http' || uri.scheme == 'https') &&
                            uri.host.isNotEmpty;
                        return ok ? null : 'Enter a valid http(s) link';
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpace.l),
                  LabeledField(
                    label: 'Title',
                    child: TextFormField(
                      controller: _title,
                      maxLength: 300,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'What is it?',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Add a title'
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpace.s),
                  LabeledField(
                    label: 'Note (optional)',
                    child: TextFormField(
                      controller: _note,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: 2000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText:
                            'Why is it worth reading? This starts the discussion.',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.l),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator.adaptive(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text('Share'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
