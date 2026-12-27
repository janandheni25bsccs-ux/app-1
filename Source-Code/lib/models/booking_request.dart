/// A booking made through a [BookingLink].
class BookingRequest {
  const BookingRequest({
    required this.id,
    required this.bookingLinkId,
    required this.requesterName,
    required this.slotStart,
    required this.slotEnd,
    required this.status,
  });

  final String id;
  final String bookingLinkId;
  final String requesterName;
  final DateTime slotStart;
  final DateTime slotEnd;
  final String status; // confirmed | cancelled

  factory BookingRequest.fromJson(Map<String, dynamic> json) =>
      BookingRequest(
        id: json['id'] as String,
        bookingLinkId: json['bookingLinkId'] as String,
        requesterName: json['requesterName'] as String,
        slotStart: DateTime.parse(json['slotStart'] as String),
        slotEnd: DateTime.parse(json['slotEnd'] as String),
        status: json['status'] as String? ?? 'confirmed',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'bookingLinkId': bookingLinkId,
        'requesterName': requesterName,
        'slotStart': slotStart.toIso8601String(),
        'slotEnd': slotEnd.toIso8601String(),
        'status': status,
      };
}
