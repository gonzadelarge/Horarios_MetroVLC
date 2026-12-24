import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_info.dart';
import '../../app/theme/app_theme.dart';
import '../../data/api/metro_api.dart';
import '../../l10n/l10n.dart';
import '../../shared/messages.dart';
import '../../shared/open_link.dart';

/// Suggestion box: name, e-mail and message, sent to the API. Nothing is kept on the phone.
/// No binding: the form owns its text controllers.
class SuggestionsView extends StatefulWidget {
  const SuggestionsView({super.key});

  static const privacyUrl = 'https://gonzadelarge.github.io/Horarios_MetroVLC/';

  // The API refuses anything outside these limits.
  static const maxName = 80;
  static const maxEmail = 254;
  static const minText = 5;
  static const maxText = 2000;

  @override
  State<SuggestionsView> createState() => _SuggestionsViewState();
}

class _SuggestionsViewState extends State<SuggestionsView> {
  static final _emailShape = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    String? error;
    try {
      await Get.find<MetroApi>().sendSuggestion(
        name: _name.text.trim(),
        email: _email.text.trim(),
        text: _text.text.trim(),
        appVersion: appVersion,
      );
    } on MetroApiException catch (e) {
      error = switch (e.statusCode) {
        400 => l10n.suggestionInvalid,
        429 => l10n.suggestionTooMany,
        _ => l10n.suggestionFailed,
      };
    }
    if (!mounted) return;
    setState(() => _sending = false);
    if (error == null) Navigator.pop(context);
    // After an error the form stays as it was, to try again.
    showMessage(error ?? l10n.suggestionSent);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.suggestions)),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + MediaQuery.paddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.suggestionIntro, style: TextStyle(fontSize: 15, height: 1.45, color: t.text)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                enabled: !_sending,
                maxLength: SuggestionsView.maxName,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(labelText: l10n.suggestionName, counterText: ''),
                validator: (v) => (v ?? '').trim().isEmpty ? l10n.suggestionNameMissing : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _email,
                enabled: !_sending,
                maxLength: SuggestionsView.maxEmail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l10n.suggestionEmail, counterText: ''),
                validator: (v) => _emailShape.hasMatch((v ?? '').trim()) ? null : l10n.suggestionEmailWrong,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _text,
                enabled: !_sending,
                maxLength: SuggestionsView.maxText,
                minLines: 5,
                maxLines: 10,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.suggestionText, alignLabelWithHint: true),
                validator: (v) =>
                    (v ?? '').trim().runes.length < SuggestionsView.minText ? l10n.suggestionTextMissing : null,
              ),
              const SizedBox(height: 8),
              Text(l10n.suggestionPrivacy, style: TextStyle(fontSize: 13, height: 1.4, color: t.muted)),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => openLink(SuggestionsView.privacyUrl),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: Text(l10n.privacyPolicy),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _sending ? null : _send,
                child: Text(_sending ? l10n.suggestionSending : l10n.suggestionSend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
