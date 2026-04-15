/// Firebase Firestore exports
library firestore;

export 'package:cloud_firestore/cloud_firestore.dart'
    show
        FirebaseFirestore,
        CollectionReference,
        DocumentReference,
        DocumentSnapshot,
        QuerySnapshot,
        QueryDocumentSnapshot,
        Query,
        WriteBatch,
        Transaction,
        FieldValue,
        Timestamp,
        GeoPoint,
        SnapshotOptions,
        SetOptions,
        GetOptions,
        AggregateQuery,
        AggregateQuerySnapshot;

export 'firestore_service.dart';
