import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/water_data_model.dart';
import '../models/announcement_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Water Data ───────────────────────────────────────────────
  Future<void> addWaterData(WaterDataModel data) async {
    await _db.collection('water_data').add(data.toMap());
  }

  Stream<List<WaterDataModel>> getWaterDataStream() {
    return _db
        .collection('water_data')
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs
              .map((doc) => WaterDataModel.fromMap(doc.data(), doc.id))
              .toList();
          docs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return docs.take(20).toList();
        });
  }

  // ── NEW ──
  Future<void> deleteWaterData(String id) async {
    await _db.collection('water_data').doc(id).delete();
  }

  // ─── Announcements ────────────────────────────────────────────
  Future<void> addAnnouncement(AnnouncementModel announcement) async {
    await _db.collection('announcements').add(announcement.toMap());
  }

  Stream<List<AnnouncementModel>> getAnnouncementsStream() {
    return _db
        .collection('announcements')
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs
              .map((doc) => AnnouncementModel.fromMap(doc.data(), doc.id))
              .toList();
          docs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return docs.take(10).toList();
        });
  }

  // ── NEW ──
  Future<void> deleteAnnouncement(String id) async {
    await _db.collection('announcements').doc(id).delete();
  }

  // ── NEW: Get all users ──
  Stream<List<Map<String, dynamic>>> getUsersStream() {
    return _db
        .collection('users')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => doc.data())
            .toList());
  }
}