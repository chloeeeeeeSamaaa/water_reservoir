import 'package:flutter/material.dart';
import '../models/water_data_model.dart';
import '../models/announcement_model.dart';
import '../services/firestore_service.dart';
import '../utils/constants.dart';

class WaterProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String computeStatus({
    required double pH,
    required double turbidity,
  }) {
    if (pH < AppConstants.phMin ||
        pH > AppConstants.phMax ||
        turbidity > AppConstants.turbidityMax) {
      return 'UNSAFE';
    }
    return 'SAFE';
  }

  Future<bool> addWaterData({
    required double pH,
    required double turbidity,
    required double temperature,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final status = computeStatus(pH: pH, turbidity: turbidity);
      final data = WaterDataModel(
        pH: pH,
        turbidity: turbidity,
        temperature: temperature,
        status: status,
        timestamp: DateTime.now(),
      );
      await _firestoreService.addWaterData(data);
      return true;
    } catch (e) {
      _setError('Failed to save: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── NEW ──
  Future<bool> deleteWaterData(String id) async {
    try {
      await _firestoreService.deleteWaterData(id);
      return true;
    } catch (e) {
      _setError('Failed to delete: $e');
      return false;
    }
  }

  Future<bool> addAnnouncement({
    required String title,
    required String message,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final announcement = AnnouncementModel(
        title: title,
        message: message,
        createdAt: DateTime.now(),
      );
      await _firestoreService.addAnnouncement(announcement);
      return true;
    } catch (e) {
      _setError('Failed to post: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── NEW ──
  Future<bool> deleteAnnouncement(String id) async {
    try {
      await _firestoreService.deleteAnnouncement(id);
      return true;
    } catch (e) {
      _setError('Failed to delete: $e');
      return false;
    }
  }

  Stream<List<WaterDataModel>> get waterStream =>
      _firestoreService.getWaterDataStream();

  Stream<List<AnnouncementModel>> get announcementStream =>
      _firestoreService.getAnnouncementsStream();

  // ── NEW ──
  Stream<List<Map<String, dynamic>>> get usersStream =>
      _firestoreService.getUsersStream();
}