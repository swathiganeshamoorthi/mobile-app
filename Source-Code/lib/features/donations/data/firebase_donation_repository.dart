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
  Stream<List<DonationPledge>> watchPledgesForAdmin() async* {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Sign in with an administrator account to view summaries.',
      );
    }

    final token = await user.getIdTokenResult(true);
    if (token.claims?['admin'] != true) {
      throw FirebaseAuthException(
        code: 'admin-required',
        message: 'Only administrators can view project summaries.',
      );
    }

    yield* _firestore
        .collection('donations')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_pledgeFromDocument)
              .toList(growable: false),
        );
  }

  @override
  Stream<List<DonationPledge>> watchPledges() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream<List<DonationPledge>>.error(
        FirebaseAuthException(
          code: 'user-not-found',
          message: 'Sign in before viewing donation history.',
        ),
      );
    }

    return _firestore
        .collection('donations')
        .where('createdBy', isEqualTo: user.uid)
        .orderBy('donationDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_pledgeFromDocument)
              .toList(growable: false),
        );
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
}

DonationPledge _pledgeFromDocument(
  QueryDocumentSnapshot<Map<String, dynamic>> document,
) {
  final data = document.data();
  return DonationPledge(
    id: document.id,
    donorName: data['donorName'] as String,
    amountCents: data['amountCents'] as int,
    currency: data['currency'] as String,
    donationDate: (data['donationDate'] as Timestamp).toDate(),
    projectId: data['projectId'] as String,
    projectTitle: data['projectTitle'] as String,
    projectOrganization: data['projectOrganization'] as String,
    projectCategory: data['projectCategory'] as String,
    status: data['status'] as String,
  );
}
