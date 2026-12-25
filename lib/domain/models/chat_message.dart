import 'package:nhap/domain/models/map_reader.dart';

/// Who sent a message.
enum SenderType implements WireEnum {
  patient('PATIENT'),
  clinician('CLINICIAN');

  const SenderType(this.wireValue);

  @override
  final String wireValue;
}

/// What a message contains.
enum MessageType implements WireEnum {
  text('TEXT'),
  voiceNote('VOICE_NOTE'),
  videoCallInvite('VIDEO_CALL_INVITE');

  const MessageType(this.wireValue);

  @override
  final String wireValue;
}

/// One message: `consultation_threads/{threadId}/messages/{messageId}`.
///
/// The content is health information: never log it.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderUid,
    required this.senderType,
    required this.msgType,
    required this.bodyText,
    this.voiceNoteData,
    this.mediaDurationSec,
    required this.isRead,
    this.createdAt,
    this.isWaitingToSend = false,
  });

  factory ChatMessage.fromMap(
    Map<String, dynamic> map, {
    required String id,
    bool isWaitingToSend = false,
  }) {
    final reader = MapReader(map, 'ChatMessage');
    return ChatMessage(
      id: id,
      senderUid: reader.string('senderUid'),
      senderType: reader.enumValue('senderType', SenderType.values),
      msgType: reader.enumValue('msgType', MessageType.values),
      bodyText: reader.string('bodyText'),
      voiceNoteData: reader.stringOrNull('voiceNoteData'),
      mediaDurationSec: reader.integerOrNull('mediaDurationSec'),
      isRead: reader.boolean('isRead'),
      createdAt: reader.dateOrNull('createdAt'),
      isWaitingToSend: isWaitingToSend,
    );
  }

  /// The Firestore document ID.
  final String id;
  final String senderUid;
  final SenderType senderType;
  final MessageType msgType;

  /// Empty for voice notes.
  final String bodyText;

  /// Compressed audio as base64. Only for voice notes. Screens should call
  /// `ConsultationRepository.loadVoiceNote` instead of reading this.
  final String? voiceNoteData;

  /// Only for voice notes.
  final int? mediaDurationSec;
  final bool isRead;

  /// Null until the server has set it, so sort null as newest.
  final DateTime? createdAt;

  /// True while a change is saved only on this device. Not a schema field: the
  /// data layer sets it from Firestore's pending-writes flag.
  final bool isWaitingToSend;

  /// The schema fields only, without the document ID. Absent optional fields
  /// are left out.
  Map<String, dynamic> toMap() => {
    'senderUid': senderUid,
    'senderType': senderType.wireValue,
    'msgType': msgType.wireValue,
    'bodyText': bodyText,
    'voiceNoteData': ?voiceNoteData,
    'mediaDurationSec': ?mediaDurationSec,
    'isRead': isRead,
    'createdAt': ?createdAt,
  };
}
