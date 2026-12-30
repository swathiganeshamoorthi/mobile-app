import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/donations/domain/donation_pledge.dart';

abstract interface class DonationRepository {
  Stream<List<DonationPledge>> watchPledges();

  Stream<List<DonationPledge>> watchPledgesForAdmin();

  Future<void> createPledge({
    required String donorName,
    required int amountCents,
    required DateTime donationDate,
    required Cause project,
  });
}
