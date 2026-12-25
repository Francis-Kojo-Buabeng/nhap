import 'dart:typed_data';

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

  /// Sends a short recording, given as compressed [audio] bytes.
  ///
  /// How the audio is stored is up to the repository. Throws an
  /// [ArgumentError] if it is too large to send.
  Future<void> sendVoiceNote(
    ConsultationThread thread, {
    required Uint8List audio,
    required int mediaDurationSec,
  });

  /// Returns the compressed audio of a voice note, ready to play.
  ///
  /// Use this instead of reading `voiceNoteData`, so screens do not depend on
  /// where the audio is stored. Throws an [ArgumentError] if [message] is not a
  /// voice note, and a `DataUnavailableException` if the audio cannot be read.
  Future<Uint8List> loadVoiceNote(String threadId, ChatMessage message);

  /// Invites the clinician to the thread's Jitsi room.
  Future<void> sendVideoCallInvite(ConsultationThread thread);
}
