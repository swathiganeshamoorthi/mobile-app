import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseDonationRepository implements DonationRepository {
  FirebaseDonationRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Future<void> createPledge({
    required String donorName,
    required int amountCents,
    required DateTime donationDate,
    required Cause project,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Sign in before saving a donation pledge.',
      );
    }

    await _firestore.collection('donations').add({
      'donorName': donorName.trim(),
      'amountCents': amountCents,
      'currency': 'USD',
      'donationDate': Timestamp.fromDate(
        DateTime(donationDate.year, donationDate.month, donationDate.day),
      ),
      'projectId': project.id,
      'projectTitle': project.title,
      'projectOrganization': project.organization,
      'projectCategory': project.category,
      'createdBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pledged',
    });
  }
}
