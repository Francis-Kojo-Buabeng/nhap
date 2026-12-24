import 'package:nhap/domain/models/chat_message.dart';
import 'package:nhap/domain/models/clinician.dart';
import 'package:nhap/domain/models/consultation_thread.dart';

/// The patient's private chats with clinicians.
///
/// Sending does not wait for the server: offline messages appear in
/// [watchMessages] with `isWaitingToSend` true. Every send method throws a
/// [StateError] if the clinician has blocked the thread. Patients cannot edit
/// messages, so there is no method to mark one as read.
abstract interface class ConsultationRepository {
  /// Watches the patient's latest [limit] threads, most recent first.
  Stream<List<ConsultationThread>> watchThreads(
    String patientUid, {
    int limit = 20,
  });

  /// Watches one thread, so the screen reacts when a clinician blocks it.
  ///
  /// Emits null if the thread does not exist.
  Stream<ConsultationThread?> watchThread(String threadId);

  /// Returns the patient's thread with [clinician], creating it if needed.
  ///
  /// Ask for consent before the first chat. The Jitsi room name must be hard to
  /// guess, because anyone who knows it can try to join.
  Future<ConsultationThread> openThread({
    required String patientUid,
    required String patientName,
    required Clinician clinician,
  });

  /// Watches the latest [limit] messages, newest first.
  ///
  /// Raise [limit] to load older messages.
  Stream<List<ChatMessage>> watchMessages(String threadId, {int limit = 30});

  Future<void> sendText(ConsultationThread thread, String bodyText);

  /// Sends a short recording as base64 text.
  ///
  /// Throws an [ArgumentError] if it is too large for the 1 MiB Firestore
  /// document limit.
  Future<void> sendVoiceNote(
    ConsultationThread thread, {
    required String voiceNoteData,
    required int mediaDurationSec,
  });

  /// Invites the clinician to the thread's Jitsi room.
  Future<void> sendVideoCallInvite(ConsultationThread thread);
}
