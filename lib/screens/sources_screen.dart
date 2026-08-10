import 'package:flutter/material.dart';

import '../widgets/custom_text.dart';

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  static const _sources = <_SourceInfo>[
    _SourceInfo('East Asia Forum', 'Analysis and regional policy commentary'),
    _SourceInfo('Change.org', 'Public petition platform'),
    _SourceInfo('Action Network', 'Advocacy and petition platform'),
    _SourceInfo('INQUIRER.net', 'Philippine news publication'),
    _SourceInfo('Philippine News Agency', 'Government news agency'),
    _SourceInfo('UP CIDS', 'University policy research center'),
    _SourceInfo('Catholic Connect Foundation', 'Humanitarian organization'),
    _SourceInfo('Asian Development Bank', 'Development institution'),
    _SourceInfo('DOST-PCAARRD ISP Platform', 'Agriculture research information'),
    _SourceInfo('The New Humanitarian', 'Humanitarian journalism'),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.fact_check_outlined,
                color: colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomText(
                  text:
                      'The collection points to original publishers. Petition items are labeled separately from reporting and analysis so their claims are not presented as independent news findings.',
                  fontSize: 12.5,
                  height: 1.5,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._sources.map(
          (source) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: CircleAvatar(
                  backgroundColor: colorScheme.secondaryContainer,
                  child: Icon(
                    Icons.language_rounded,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                title: CustomText(
                  text: source.name,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: CustomText(
                    text: source.description,
                    fontSize: 11.5,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SourceInfo {
  const _SourceInfo(this.name, this.description);

  final String name;
  final String description;
}
