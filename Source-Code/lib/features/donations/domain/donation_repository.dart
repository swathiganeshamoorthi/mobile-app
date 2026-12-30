import 'package:charitysync/features/causes/domain/cause.dart';

abstract interface class DonationRepository {
  Future<void> createPledge({
    required String donorName,
    required int amountCents,
    required DateTime donationDate,
    required Cause project,
  });
}
