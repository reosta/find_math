import 'package:flutter/material.dart';

import 'package:find_math/features/legal/view/legal_document_layout.dart';
import 'package:find_math/l10n/generated/app_localizations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LegalDocumentLayout(
      title: l.aboutTitle,
      content: l.aboutContent,
      titleSeed: 421,
    );
  }
}
