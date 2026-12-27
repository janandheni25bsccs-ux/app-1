import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../models/booking_link.dart';
import '../../models/booking_request.dart';
import '../../state/app_state.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/navigation/app_navigation_drawer.dart';
import 'booking_link_editor_screen.dart';
import 'booking_preview_screen.dart';

/// M6: Create and manage shareable booking links, and review bookings.
class BookingLinkScreen extends StatelessWidget {
  const BookingLinkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<BookingLink> links = state.bookingLinks;
    final List<BookingRequest> requests = state.bookingRequests
        .where((BookingRequest r) => r.status == 'confirmed')
        .toList()
      ..sort((a, b) => a.slotStart.compareTo(b.slotStart));

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Booking Links'),
        actions: <Widget>[
          IconButton(
            tooltip: 'New booking link',
            icon: const Icon(Icons.add_link),
            onPressed: () => _openEditor(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        children: <Widget>[
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Let others pick a time that works',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Share a link and visitors only see slots that are free on '
                    'all of your enabled calendars.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _openEditor(context),
                    icon: const Icon(Icons.add_link),
                    label: const Text('Create booking link'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Your links',
            subtitle: '${links.length} link(s)',
          ),
          const SizedBox(height: 8),
          if (links.isEmpty)
            AppEmptyState(
              icon: Icons.link_outlined,
              title: 'No booking links yet',
              message: 'Create a link to share your availability.',
              action: FilledButton.icon(
                onPressed: () => _openEditor(context),
                icon: const Icon(Icons.add_link),
                label: const Text('Create booking link'),
              ),
            )
          else
            for (final BookingLink link in links) ...<Widget>[
              _BookingLinkCard(link: link, state: state),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Upcoming bookings',
            subtitle: requests.isEmpty
                ? 'Nothing booked through your links yet'
                : '${requests.length} confirmed',
          ),
          const SizedBox(height: 8),
          if (requests.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.event_available_outlined),
                title: Text('No bookings yet'),
                subtitle: Text('Guests who book a slot will appear here.'),
              ),
            )
          else
            for (final BookingRequest request in requests)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    child: Icon(
                      Icons.person_outline,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  title: Text(request.requesterName),
                  subtitle: Text(
                    '${DateTimeUtils.dateLabel(request.slotStart)} · '
                    '${DateTimeUtils.timeLabel(request.slotStart)} – '
                    '${DateTimeUtils.timeLabel(request.slotEnd)}',
                  ),
                  trailing: Text(
                    _linkTitle(state, request.bookingLinkId),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static String _linkTitle(AppState state, String linkId) {
    for (final BookingLink link in state.bookingLinks) {
      if (link.id == linkId) return link.title;
    }
    return 'Booking';
  }

  Future<void> _openEditor(BuildContext context) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const BookingLinkEditorScreen(),
      ),
    );
    if (saved != true || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking link saved.')),
    );
  }
}

class _BookingLinkCard extends StatelessWidget {
  const _BookingLinkCard({required this.link, required this.state});

  final BookingLink link;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        link.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${DateTimeUtils.durationLabel(link.durationMinutes)} · '
                        '${link.availableWindowStartHour}:00–'
                        '${link.availableWindowEndHour}:00 · '
                        '${link.isActive ? 'Active' : 'Paused'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: link.isActive,
                  onChanged: (bool value) =>
                      state.upsertBookingLink(link.copyWith(isActive: value)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.link, size: 18, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      link.displayUrl,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: <Widget>[
                FilledButton.tonalIcon(
                  onPressed: () => _openPreview(context),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Open booking page'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _copyLink(context),
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  label: const Text('Copy link'),
                ),
                TextButton.icon(
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: () => _delete(context),
                  icon: Icon(Icons.delete_outline, color: colors.error, size: 18),
                  label: Text('Delete', style: TextStyle(color: colors.error)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: link.displayUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking link copied to clipboard.')),
    );
  }

  Future<void> _openPreview(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BookingPreviewScreen(slug: link.slug),
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BookingLinkEditorScreen(link: link),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete booking link?'),
        content: Text(
          '${link.displayUrl} will stop accepting new bookings.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.deleteBookingLink(link.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking link deleted.')),
    );
  }
}
