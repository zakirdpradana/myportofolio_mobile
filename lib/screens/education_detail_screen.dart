import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    final local = date.toLocal();

    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final monthName = months[local.month - 1];
    return '$monthName ${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(education.institutionName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (education.thumbnail.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  education.thumbnail,
                  height: 150,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 64),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              education.institutionName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Chip(label: Text(education.isOngoing ? 'Ongoing' : 'Completed')),
            const SizedBox(height: 12),
            Text('ID: ${education.id ?? '-'}'),
            const SizedBox(height: 4),
            Text('Started At: ${_formatDate(education.startedAt)}'),
            const SizedBox(height: 4),
            Text(
              'Ended At: ${(education.isOngoing || education.endedAt == null) ? '-' : _formatDate(education.endedAt)}',
            ),
            const Divider(height: 24),
            Text('Description', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(education.description),
          ],
        ),
      ),
    );
  }
}
