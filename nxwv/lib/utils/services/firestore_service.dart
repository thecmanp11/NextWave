import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirebaseService {
  FirebaseService(
    this.ref,
    // this.fbAuth,
    this.fs,
    // this.fbStorage,
    // this.fbFunctions,
  );

  final Ref ref;
  // final FirebaseAuth fbAuth;
  final FirebaseFirestore fs;
  // final FirebaseStorage fbStorage;
  // final FirebaseFunctions fbFunctions;
}

final firebaseServiceProvider = Provider<FirebaseService>(
  isAutoDispose: true,
  (ref) {
    // final fbAuth = ref.watch(firebaseAuthProvider);
    final fs = ref.watch(firestoreProvider);
    // final fbStore = ref.watch(firebaseStorageProvider);
    // final fbFn = ref.watch(firebaseFunctionsProvider);
    final fbService = FirebaseService(ref, fs);
    return fbService;
  },
);

// final firebaseAuthProvider =
//     Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

// final firebaseStorageProvider =
//     Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);

// final firebaseFunctionsProvider =
//     Provider<FirebaseFunctions>((ref) => FirebaseFunctions.instance);

// final firebaseMessagingProvider =
//     Provider<FirebaseMessaging>((ref) => FirebaseMessaging.instance);
