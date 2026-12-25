import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/admin_collection.dart' show AdminPickedImage;
import 'store_admin.dart';
import 'store_admin_strings.dart';

enum StoreAdminStatus { loading, ready, failure }

final class StoreAdminState {
  const StoreAdminState({
    this.status = StoreAdminStatus.loading,
    this.categories = const [],
    this.products = const [],
    this.orders = const [],
    this.message,
    this.busy = false,
    this.loadedAt,
  });

  final StoreAdminStatus status;
  final List<StoreAdminCategory> categories;
  final List<StoreAdminProduct> products;
  final List<StoreAdminOrder> orders;

  /// Last action error (shown as a message, the lists stay as they were).
  final String? message;
  final bool busy;

  /// When the lists were last read from the server; the dashboard header
  /// shows it so the owner knows how fresh the numbers are.
  final DateTime? loadedAt;

  StoreAdminState copyWith({
    StoreAdminStatus? status,
    List<StoreAdminCategory>? categories,
    List<StoreAdminProduct>? products,
    List<StoreAdminOrder>? orders,
    String? Function()? message,
    bool? busy,
    DateTime? loadedAt,
  }) => StoreAdminState(
    status: status ?? this.status,
    categories: categories ?? this.categories,
    products: products ?? this.products,
    orders: orders ?? this.orders,
    message: message != null ? message() : this.message,
    busy: busy ?? this.busy,
    loadedAt: loadedAt ?? this.loadedAt,
  );
}

/// Loads and edits one store app's catalog and orders. Pure UI state over the
/// repository (rule 12).
final class StoreAdminCubit extends Cubit<StoreAdminState> {
  StoreAdminCubit({
    required StoreAdminRepository repository,
    required this.appId,
  }) : _repo = repository,
       super(const StoreAdminState());

  final StoreAdminRepository _repo;
  final String appId;

  String _msg(Object e) => e is StoreAdminException
      ? e.message
      : StoreAdminStrings.forAppLanguage.genericError;

  Future<void> load() async {
    emit(state.copyWith(status: StoreAdminStatus.loading, message: () => null));
    try {
      final cats = await _repo.categories(appId);
      final prods = await _repo.products(appId);
      final orders = await _repo.orders(appId);
      emit(
        StoreAdminState(
          status: StoreAdminStatus.ready,
          categories: cats,
          products: prods,
          orders: orders,
          loadedAt: DateTime.now(),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: StoreAdminStatus.failure,
          message: () => _msg(e),
        ),
      );
    }
  }

  /// Runs [action] then reloads; on failure keeps the lists and shows the
  /// message. Returns true on success.
  Future<bool> _act(Future<void> Function() action) async {
    emit(state.copyWith(busy: true, message: () => null));
    try {
      await action();
    } catch (e) {
      emit(state.copyWith(busy: false, message: () => _msg(e)));
      return false;
    }
    try {
      final cats = await _repo.categories(appId);
      final prods = await _repo.products(appId);
      final orders = await _repo.orders(appId);
      emit(
        StoreAdminState(
          status: StoreAdminStatus.ready,
          categories: cats,
          products: prods,
          orders: orders,
          loadedAt: DateTime.now(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(busy: false, message: () => _msg(e)));
    }
    return true;
  }

  Future<bool> saveCategory(StoreAdminCategoryInput input, {String? id}) =>
      _act(() async {
        final msg = validateCategory(input);
        if (msg != null) throw StoreAdminException('INVALID_NAME', msg);
        if (id == null) {
          await _repo.createCategory(appId, input);
        } else {
          await _repo.updateCategory(appId, id, input);
        }
      });

  Future<bool> deleteCategory(String id) =>
      _act(() => _repo.deleteCategory(appId, id));

  Future<bool> saveProduct(StoreAdminProductInput input, {String? id}) =>
      _act(() async {
        final msg = validateProduct(input);
        if (msg != null) throw StoreAdminException('INVALID_PRICE', msg);
        if (id == null) {
          await _repo.createProduct(appId, input);
        } else {
          await _repo.updateProduct(appId, id, input);
        }
      });

  /// Uploads a picked image and returns its URL; failures propagate to the
  /// caller (the field shows them next to the button).
  Future<String> uploadImage(AdminPickedImage image) =>
      _repo.uploadImage(appId, image);

  Future<bool> deleteProduct(String id) =>
      _act(() => _repo.deleteProduct(appId, id));

  Future<bool> setOrderStatus(String orderId, StoreOrderStatus status) =>
      _act(() async {
        await _repo.setOrderStatus(appId, orderId, status);
      });
}
