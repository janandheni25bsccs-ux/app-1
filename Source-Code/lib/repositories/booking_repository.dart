import '../core/constants/app_constants.dart';
import '../models/booking_link.dart';
import '../models/booking_request.dart';
import '../services/storage_service.dart';

/// CRUD layer for booking links and the slots booked through them.
class BookingRepository {
  BookingRepository(this._storage);

  final StorageService _storage;

  List<BookingLink> _links = <BookingLink>[];
  List<BookingRequest> _requests = <BookingRequest>[];

  List<BookingLink> get links => List.unmodifiable(_links);
  List<BookingRequest> get requests => List.unmodifiable(_requests);

  Future<void> load() async {
    final List<Map<String, dynamic>> linkJson =
        await _storage.readList(AppConstants.keyBookingLinks);
    final List<Map<String, dynamic>> reqJson =
        await _storage.readList(AppConstants.keyBookings);
    _links = linkJson.map(BookingLink.fromJson).toList();
    _requests = reqJson.map(BookingRequest.fromJson).toList();
  }

  Future<void> save() async {
    await _storage.writeList(
      AppConstants.keyBookingLinks,
      _links.map((BookingLink l) => l.toJson()).toList(),
    );
    await _storage.writeList(
      AppConstants.keyBookings,
      _requests.map((BookingRequest r) => r.toJson()).toList(),
    );
  }

  Future<void> replaceAll({
    required List<BookingLink> links,
    List<BookingRequest>? requests,
  }) async {
    _links = List<BookingLink>.from(links);
    _requests = List<BookingRequest>.from(requests ?? const <BookingRequest>[]);
    await save();
  }

  BookingLink? findBySlug(String slug) {
    for (final BookingLink link in _links) {
      if (link.slug == slug) return link;
    }
    return null;
  }

  Future<void> upsertLink(BookingLink link) async {
    final int index = _links.indexWhere((BookingLink l) => l.id == link.id);
    if (index == -1) {
      _links.add(link);
    } else {
      _links[index] = link;
    }
    await save();
  }

  Future<void> deleteLink(String id) async {
    _links.removeWhere((BookingLink l) => l.id == id);
    await save();
  }

  Future<void> addRequest(BookingRequest request) async {
    _requests.add(request);
    await save();
  }
}
