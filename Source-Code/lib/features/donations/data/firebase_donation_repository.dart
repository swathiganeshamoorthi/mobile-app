import 'package:charitysync/features/causes/domain/cause.dart';
import 'package:charitysync/features/donations/domain/donation_pledge.dart';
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
  Stream<List<DonationPledge>> watchMyPledges() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.error(
        FirebaseAuthException(
          code: 'user-not-found',
          message: 'Sign in to view donation history.',
        ),
      );
    }

    return _firestore
        .collection('donations')
        .where('createdBy', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      final pledges = snapshot.docs.map(_pledgeFromDocument).toList()
        ..sort((first, second) =>
            second.donationDate.compareTo(first.donationDate));
      return List.unmodifiable(pledges);
    });
  }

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

  DonationPledge _pledgeFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final donationDate = data['donationDate'];
    final amountCents = data['amountCents'];
    if (donationDate is! Timestamp || amountCents is! int) {
      throw FormatException('Donation record ${document.id} is invalid.');
    }

    String requiredString(String key) {
      final value = data[key];
      if (value is! String) {
        throw FormatException(
          'Donation record ${document.id} has an invalid $key.',
        );
      }
      return value;
    }

    return DonationPledge(
      id: document.id,
      donorName: requiredString('donorName'),
      amountCents: amountCents,
      currency: requiredString('currency'),
      donationDate: donationDate.toDate(),
      projectId: requiredString('projectId'),
      projectTitle: requiredString('projectTitle'),
      projectOrganization: requiredString('projectOrganization'),
      projectCategory: requiredString('projectCategory'),
      status: requiredString('status'),
    );
  }
}
