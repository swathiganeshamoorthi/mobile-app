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
    _pledgesStream = widget.donationRepository.watchPledges();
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
                final pledges = snapshot.data ?? const <DonationPledge>[];
                final totalCents = pledges.fold<int>(
                  0,
                  (total, pledge) => total + pledge.amountCents,
                );

                return ListView(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                  children: [
                    const Text(
                      'YOUR GIVING',
                      style: TextStyle(
                        color: AppTheme.mutedInk,
                        fontSize: 11,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Donation history',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppTheme.ink,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Review the pledges you have saved. These are not processed payments.',
                      style: TextStyle(
                        color: AppTheme.mutedInk,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (snapshot.hasError)
                      _HistoryError(onRetry: _reload)
                    else if (snapshot.connectionState ==
                            ConnectionState.waiting &&
                        !snapshot.hasData)
                      const _HistoryLoading()
                    else if (pledges.isEmpty)
                      const _HistoryEmpty()
                    else ...[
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
                        _PledgeCard(
                          key: ValueKey(pledge.id),
                          pledge: pledge,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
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
      _pledgesStream = widget.donationRepository.watchPledges();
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
  const _PledgeCard({
    required this.pledge,
    super.key,
  });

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
                '${pledge.currency} ${_formatCurrency(pledge.amountCents)}',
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
                  pledge.status == 'pledged' ? 'Pledged' : pledge.status,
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

class _HistoryLoading extends StatelessWidget {
  const _HistoryLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 64),
      child: Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
    );
  }
}

class _HistoryEmpty extends StatelessWidget {
  const _HistoryEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.volunteer_activism_rounded,
            size: 36,
            color: AppTheme.primary,
          ),
          SizedBox(height: 12),
          Text(
            'No pledges yet',
            style: TextStyle(
              color: AppTheme.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your saved donation pledges will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.mutedInk,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: AppTheme.mutedInk),
          const SizedBox(height: 10),
          const Text(
            'Could not load donation history',
            style: TextStyle(
              color: AppTheme.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.mutedInk, fontSize: 13),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

String _formatCurrency(int amountCents) {
  final dollars = formatAmount(amountCents ~/ 100);
  final cents = (amountCents % 100).toString().padLeft(2, '0');
  return '$dollars.$cents';
}