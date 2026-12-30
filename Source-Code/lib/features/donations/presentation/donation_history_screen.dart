import 'package:charitysync/app/theme/app_theme.dart';
import 'package:charitysync/core/utils/format_amount.dart';
import 'package:charitysync/features/donations/domain/donation_pledge.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:flutter/material.dart';

class DonationHistoryScreen extends StatefulWidget {
  const DonationHistoryScreen({
    required this.donationRepository,
    super.key,
  });

  final DonationRepository donationRepository;

  @override
  State<DonationHistoryScreen> createState() => _DonationHistoryScreenState();
}

class _DonationHistoryScreenState extends State<DonationHistoryScreen> {
  late Stream<List<DonationPledge>> _pledgesStream;

  @override
  void initState() {
    super.initState();
    _pledgesStream = widget.donationRepository.watchMyPledges();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            constraints.maxWidth.clamp(0.0, 760.0).toDouble();

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: StreamBuilder<List<DonationPledge>>(
              stream: _pledgesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _HistoryMessage(
                    icon: Icons.cloud_off_rounded,
                    title: 'Could not load donation history',
                    message:
                        'Sign in again or check your connection, then retry.',
                    actionLabel: 'Try again',
                    onAction: _reload,
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primary,
                    ),
                  );
                }

                final pledges = snapshot.data ?? const <DonationPledge>[];
                if (pledges.isEmpty) {
                  return const _HistoryMessage(
                    icon: Icons.volunteer_activism_outlined,
                    title: 'No pledges yet',
                    message:
                        'Pledges you save for a project will appear here.',
                  );
                }

                final totalCents = pledges.fold<int>(
                  0,
                  (total, pledge) => total + pledge.amountCents,
                );

                return ListView(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                  children: [
                    Text(
                      'Donation history',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppTheme.ink,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Your saved donation pledges',
                      style: TextStyle(
                        color: AppTheme.mutedInk,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _HistorySummary(
                      pledgeCount: pledges.length,
                      totalCents: totalCents,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Recent pledges',
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final pledge in pledges) ...[
                      _PledgeCard(pledge: pledge),
                      const SizedBox(height: 12),
                    ],
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'These are pledges only. Payments are not processed.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.mutedInk,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _reload() {
    setState(() {
      _pledgesStream = widget.donationRepository.watchMyPledges();
    });
  }
}

class _HistorySummary extends StatelessWidget {
  const _HistorySummary({
    required this.pledgeCount,
    required this.totalCents,
  });

  final int pledgeCount;
  final int totalCents;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3478E5), AppTheme.navy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(35),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$pledgeCount ${pledgeCount == 1 ? 'pledge' : 'pledges'}',
                  style: TextStyle(
                    color: Colors.white.withAlpha(220),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total pledged ${_formatCurrency(totalCents)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PledgeCard extends StatelessWidget {
  const _PledgeCard({required this.pledge});

  final DonationPledge pledge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pledge.projectTitle,
                      style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pledge.projectOrganization,
                      style: const TextStyle(
                        color: AppTheme.mutedInk,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _formatCurrency(pledge.amountCents),
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: AppTheme.mutedInk,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  MaterialLocalizations.of(context)
                      .formatMediumDate(pledge.donationDate),
                  style: const TextStyle(
                    color: AppTheme.mutedInk,
                    fontSize: 12,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.paleBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(pledge.status),
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryMessage extends StatelessWidget {
  const _HistoryMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppTheme.mutedInk),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.mutedInk,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatCurrency(int amountCents) {
  final dollars = formatAmount(amountCents ~/ 100);
  final cents = (amountCents % 100).toString().padLeft(2, '0');
  return '\$$dollars.$cents';
}

String _statusLabel(String status) {
  return status == 'pledged' ? 'Pledged' : status;
}
