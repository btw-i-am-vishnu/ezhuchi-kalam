import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/app_settings.dart';
import '../widgets/brand_title.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: BrandTitle(title: strings.text('Settings'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(strings.text('Location & privacy')),
                    subtitle: Text(strings.text(
                      'When enabled, reports can use your current location. When disabled, choose a pin on the map.',
                    )),
                  ),
                  SwitchListTile.adaptive(
                    secondary: const Icon(Icons.gps_fixed),
                    title: Text(strings.text('Use device GPS')),
                    subtitle: Text(strings.text(AppSettings.instance.gpsEnabled
                        ? 'GPS is on'
                        : 'GPS is off')),
                    value: AppSettings.instance.gpsEnabled,
                    onChanged: AppSettings.instance.setGpsEnabled,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.language),
                      title: Text(strings.text('Language')),
                      subtitle: Text(strings.text('Choose app language')),
                    ),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'en',
                          label: Text(strings.text('English')),
                          icon: const Icon(Icons.translate),
                        ),
                        ButtonSegment(
                          value: 'ta',
                          label: Text(strings.text('Tamil')),
                          icon: const Icon(Icons.translate),
                        ),
                      ],
                      selected: {AppSettings.instance.languageCode},
                      onSelectionChanged: (selection) =>
                          AppSettings.instance.setLanguage(selection.first),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
