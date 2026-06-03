import 'package:flutter/material.dart';

import 'package:find_math/features/legal/legal_content_loader.dart';
import 'package:find_math/features/legal/view/legal_document_layout.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return LegalDocumentLayout(
      title: l.privacyPolicyTitle,
      titleSeed: 401,
      contentLoader: () =>
          LegalContentLoader.load('assets/legal/privacy.txt', lang),
    );
  }
}