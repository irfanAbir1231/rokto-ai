import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../repositories/admin_repository.dart';

final adminSessionProvider = StateProvider<bool>((ref) => false);

final adminReturnPathProvider = StateProvider<String>((ref) => '/home');

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

final adminCollectionCountProvider = FutureProvider.autoDispose
    .family<int, AdminCollection>((ref, collection) {
      return ref.watch(adminRepositoryProvider).fetchCount(collection);
    });

final adminCollectionDocumentsProvider = FutureProvider.autoDispose
    .family<List<AdminDocument>, AdminCollection>((ref, collection) {
      return ref.watch(adminRepositoryProvider).fetchDocuments(collection);
    });
