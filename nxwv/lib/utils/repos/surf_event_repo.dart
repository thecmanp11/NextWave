import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nxwv/utils/models/surf_event_model.dart';
import 'package:nxwv/utils/services/firestore_service.dart';

class SurfEventRepo {
  SurfEventRepo({required this.firestore});
  final FirebaseFirestore firestore;

  //
  // Paths --
  static String surfEventPath() => 'surf_events';
  static String surfEventIdPath(String seId) => '${surfEventPath()}/$seId';

  ///
  // CREATE
  ///

  ///
  // READ
  ///

  Stream<List<SurfEvent>> watchSurfEventQuery(Query<SurfEvent> query) {
    print('watchSurfEventQuery: listener attached');
    return query.snapshots().map((snapshot) {
      print(
        'watchSurfEventQuery: snapshot fired — ${snapshot.docs.length} docs, '
        '${snapshot.docChanges.length} changed, fromCache=${snapshot.metadata.isFromCache}',
      );
      return snapshot.docs.map((docSnapshot) => docSnapshot.data()).toList();
    });
  }

  ///
  // UPDATE
  ///

  ///
  // DELETE
  ///

  //
  // References --
  DocumentReference<SurfEvent> _surfEventIdRef(String seId) => firestore
      .doc(surfEventIdPath(seId))
      .withConverter(
        fromFirestore: (doc, _) => SurfEvent.fromJson(doc.data()!),
        // toFirestore: (SurfEvent se, _) => se.toJson(),
        toFirestore: (SurfEvent se, _) => {},
      );
  Query<SurfEvent> surfEventIdQuery(String fbkId) => firestore
      .collection(surfEventIdPath(fbkId))
      .withConverter(
        fromFirestore: (doc, _) => SurfEvent.fromJson(doc.data()!),
        // toFirestore: (SurfEvent se, _) => se.toJson(),
        toFirestore: (SurfEvent se, _) => {},
      );

  DocumentReference<SurfEvent> _surfEventRef() => firestore
      .doc(surfEventPath())
      .withConverter(
        fromFirestore: (doc, _) => SurfEvent.fromJson(doc.data()!),
        // toFirestore: (SurfEvent se, _) => se.toJson(),
        toFirestore: (SurfEvent se, _) => {},
      );
  Query<SurfEvent> surfEventQuery() => firestore
      .collection(surfEventPath())
      .withConverter(
        fromFirestore: (doc, _) => SurfEvent.fromJson(doc.data()!),
        // toFirestore: (SurfEvent se, _) => se.toJson(),
        toFirestore: (SurfEvent se, _) => {},
      );
}

final surfEventRepoProvider = Provider<SurfEventRepo>((ref) {
  final fsRepo = ref.watch(firestoreProvider);
  final surfEventRepo = SurfEventRepo(firestore: fsRepo);
  return surfEventRepo;
});

// abstract class SurfEventRepo {
//   Stream<List<SurfEvent>> watchForecasts();
// }

/// Current implementation: reads assets/data/.json and emits it as a stream.
/// Change `pollInterval` to `null` if you only want a single emission on load.
// class PsuedoSurfEventRepo {
//   PsuedoSurfEventRepo({
//     this.assetPath = 'assets/data/local_results_v2.json',
//     this.pollInterval = const Duration(seconds: 3),
//   });

//   final String assetPath;
//   final Duration? pollInterval;

//   Future<List<SurfEvent>> _loadOnce() async {
//     final raw = await rootBundle.loadString(assetPath);
//     final decoded = jsonDecode(raw) as List<dynamic>;
//     return decoded
//         .map((item) => SurfEvent.fromJson(item as Map<String, dynamic>))
//         .toList();
//   }

//   Stream<List<SurfEvent>> watchForecasts() async* {
//     yield await _loadOnce();

//     if (pollInterval != null) {
//       await for (final _ in Stream.periodic(pollInterval!)) {
//         yield await _loadOnce();
//       }
//     }
//   }
// }

/// Future Firestore implementation:
/// class SurfEventRepo implements SurfEventRepo {
///   SurfEventRepo(this._firestore);
///   final FirebaseFirestore _firestore;
///
///   @override
///   Stream<List<SurfEvent>> watchForecasts() {
///     return _firestore
///         .collection('surf_forecasts') // your collection name
///         .snapshots()
///         .map((snap) => snap.docs.map((d) => SurfEvent.fromJson(d.data())).toList());
///   }
/// }

// final surfEventRepoProvider = Provider<PsuedoSurfEventRepo>(
//   isAutoDispose: true,
//   (ref) => PsuedoSurfEventRepo(),
// );

// final surfEventRepoProvider = Provider<SurfEventRepo>(
//   isAutoDispose: true,
//   (ref) => SurfEventRepo(),
// );
