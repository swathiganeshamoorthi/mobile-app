class DonationPledge {
  const DonationPledge({
    required this.id,
    required this.donorName,
    required this.amountCents,
    required this.currency,
    required this.donationDate,
    required this.projectId,
    required this.projectTitle,
    required this.projectOrganization,
    required this.projectCategory,
    required this.status,
  });

  final String id;
  final String donorName;
  final int amountCents;
  final String currency;
  final DateTime donationDate;
  final String projectId;
  final String projectTitle;
  final String projectOrganization;
  final String projectCategory;
  final String status;
}
