import 'package:flutter_test/flutter_test.dart';
import 'package:malem/features/requests/domain/service_request.dart';
import 'package:malem/features/reviews/domain/review.dart';
import 'package:malem/features/tracking/domain/mission_flow.dart';

void main() {
  test('étapes du suivi', () {
    expect(MissionFlow.stepOf(RequestStatus.assigned), TrackingStep.accepted);
    expect(MissionFlow.stepOf(RequestStatus.onSite), TrackingStep.onSite);
    expect(MissionFlow.stepOf(RequestStatus.open), isNull);
    expect(
      MissionFlow.nextForArtisan(RequestStatus.assigned),
      RequestStatus.onTheWay,
    );
    expect(
      MissionFlow.nextForArtisan(RequestStatus.onSite),
      RequestStatus.done,
    );
    expect(MissionFlow.nextForArtisan(RequestStatus.done), isNull);
  });

  test('annulation par le client : jusqu’à « en route »', () {
    expect(MissionFlow.clientCanCancel(RequestStatus.open), isTrue);
    expect(MissionFlow.clientCanCancel(RequestStatus.onTheWay), isTrue);
    expect(MissionFlow.clientCanCancel(RequestStatus.onSite), isFalse);
    expect(MissionFlow.clientCanCancel(RequestStatus.done), isFalse);
  });

  test('liens d’appel, WhatsApp et itinéraire', () {
    expect(ContactLinks.call('+212600000001').toString(), 'tel:+212600000001');
    expect(
      ContactLinks.whatsapp('+212600000001').toString(),
      'https://wa.me/212600000001',
    );
    final d = ContactLinks.directions(
      const GeoLocation(lat: 35.778, lng: -5.787),
    );
    expect(d.host, 'www.google.com');
    expect(d.queryParameters['destination'], '35.778,-5.787');
  });

  test('note moyenne recalculée', () {
    final u = RatingUpdate.after(sum: 9, count: 2, stars: 3);
    expect(u.ratingSum, 12);
    expect(u.ratingCount, 3);
    expect(u.rating, 4);
    expect(ReviewRules.isValid(0, ''), isFalse);
    expect(ReviewRules.isValid(5, 'Parfait'), isTrue);
    expect(Review.idFor('r1', 'sara'), 'r1_sara');
  });
}
