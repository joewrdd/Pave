import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/data/core/models/cached_user.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/error/app_exception.dart';

import '../session/user_session_manager.dart';

/// Base controller for all GetX controllers.
///
/// Features:
///   - `isLoading` / `errorMessage` reactive state.
///   - `userSession` / `currentUser` / `isLoggedIn` getters.
///   - `handleAsyncOperation()` for standardized async + error handling.
///   - `registerDisposer()` for mixin-driven auto-cleanup.
///
/// All mixins below compose with `mixin X on BaseController` and call
/// `registerDisposer(_disposeX)` in their init method. No need to override
/// `onClose` in subclasses unless you have controller-specific resources.
abstract class BaseController extends GetxController {
  final RxBool _isLoading = false.obs;
  final RxString _errorMessage = ''.obs;

  final List<VoidCallback> _disposers = [];

  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  bool get hasError => _errorMessage.value.isNotEmpty;

  UserSessionManager get userSession => Get.find<UserSessionManager>();
  CachedUser? get currentUser => userSession.currentUser;
  bool get isLoggedIn => userSession.isLoggedIn;

  void setLoading(bool loading) {
    if (isClosed) return;
    _isLoading(loading);
  }

  void setError(String error) {
    if (isClosed) return;
    _errorMessage(error);
  }

  void clearError() {
    if (isClosed) return;
    _errorMessage('');
  }

  /// Mixins should call this during their `initX()` method to register
  /// cleanup logic. Disposers fire automatically in [onClose].
  @protected
  void registerDisposer(VoidCallback dispose) {
    _disposers.add(dispose);
  }

  /// Wraps an async operation with loading state + error mapping.
  Future<T?> handleAsyncOperation<T>(
    Future<T> Function() operation, {
    bool showLoading = true,
    String? errorPrefix,
    void Function(Object error)? onError,
  }) async {
    try {
      if (showLoading) setLoading(true);
      clearError();
      return await operation();
    } catch (e) {
      final String message;
      if (e is AppException) {
        message = errorPrefix != null
            ? '$errorPrefix: ${e.userMessage}'
            : e.userMessage;
      } else {
        message = errorPrefix ?? 'An unexpected error occurred';
      }
      setError(message);
      onError?.call(e);
      return null;
    } finally {
      if (showLoading) setLoading(false);
    }
  }

  @override
  void onClose() {
    for (final dispose in _disposers) {
      dispose();
    }
    _disposers.clear();
    _isLoading.close();
    _errorMessage.close();
    super.onClose();
  }
}

// =========================================================================
// REFRESHABLE
// =========================================================================

mixin RefreshableController on BaseController {
  Future<void> refreshData();

  void onRefresh() async {
    await handleAsyncOperation(refreshData);
  }
}

// =========================================================================
// PAGE-NUMBER PAGINATION
// =========================================================================

mixin PaginatedController on BaseController {
  final RxInt _currentPage = 1.obs;
  final RxBool _hasMoreData = true.obs;
  final RxBool _isLoadingMore = false.obs;

  int get currentPage => _currentPage.value;
  bool get hasMoreData => _hasMoreData.value;
  bool get isLoadingMore => _isLoadingMore.value;

  Future<List<T>> loadPage<T>(int page);

  void initPagination() {
    registerDisposer(_disposePagination);
  }

  Future<void> loadMore<T>(RxList<T> items) async {
    if (isClosed || _isLoadingMore.value || !_hasMoreData.value) return;
    _isLoadingMore(true);
    try {
      final newItems = await loadPage<T>(_currentPage.value + 1);
      if (isClosed) return;
      if (newItems.isNotEmpty) {
        items.addAll(newItems);
        _currentPage(_currentPage.value + 1);
      } else {
        _hasMoreData(false);
      }
    } catch (e) {
      if (!isClosed) {
        setError(
          e is AppException ? e.userMessage : 'Failed to load more items',
        );
      }
    } finally {
      if (!isClosed) _isLoadingMore(false);
    }
  }

  void resetPagination() {
    if (isClosed) return;
    _currentPage(1);
    _hasMoreData(true);
    _isLoadingMore(false);
  }

  void _disposePagination() {
    _currentPage.close();
    _hasMoreData.close();
    _isLoadingMore.close();
  }
}

// =========================================================================
// CURSOR PAGINATION (with INVALID_CURSOR auto-recovery)
// =========================================================================

class CursorPage<T> {
  const CursorPage({
    required this.items,
    this.nextCursor,
    required this.hasMore,
  });
  final List<T> items;
  final String? nextCursor;
  final bool hasMore;
}

/// Cursor-based pagination with `INVALID_CURSOR` recovery.
///
/// On `ValidationException` with `errorCode == 'INVALID_CURSOR'` the mixin
/// silently resets the cursor and reloads from page 1. Capped at one
/// recovery attempt per call so a misbehaving server can't infinite-loop.
mixin CursorPaginatedController<T> on BaseController {
  final RxList<T> items = <T>[].obs;
  final RxBool _hasMore = true.obs;
  final RxBool _isLoadingMore = false.obs;
  String? _cursor;
  bool _recoveringFromInvalidCursor = false;

  String? get cursor => _cursor;
  bool get hasMore => _hasMore.value;
  bool get isLoadingMore => _isLoadingMore.value;

  Future<CursorPage<T>> fetchPage(String? cursor);

  void initCursorPagination() {
    registerDisposer(_disposeCursorPagination);
  }

  Future<void> loadFirstPage() async {
    if (isClosed) return;
    _cursor = null;
    _hasMore(true);
    items.clear();
    await loadNextPage();
  }

  Future<void> loadNextPage() async {
    if (isClosed || _isLoadingMore.value || !_hasMore.value) return;
    _isLoadingMore(true);
    try {
      final page = await fetchPage(_cursor);
      if (isClosed) return;
      items.addAll(page.items);
      _cursor = page.nextCursor;
      _hasMore(page.hasMore);
    } on ValidationException catch (e) {
      if (e.errorCode == 'INVALID_CURSOR' && !_recoveringFromInvalidCursor) {
        await _recoverFromInvalidCursor();
      } else if (!isClosed) {
        _setPaginationError(e);
      }
    } catch (e) {
      if (!isClosed) _setPaginationError(e);
    } finally {
      if (!isClosed) _isLoadingMore(false);
    }
  }

  void resetCursorPagination() {
    if (isClosed) return;
    _cursor = null;
    _hasMore(true);
    _isLoadingMore(false);
    _recoveringFromInvalidCursor = false;
    items.clear();
  }

  Future<void> _recoverFromInvalidCursor() async {
    _recoveringFromInvalidCursor = true;
    try {
      _cursor = null;
      _hasMore(true);
      items.clear();
      final page = await fetchPage(null);
      if (isClosed) return;
      items.addAll(page.items);
      _cursor = page.nextCursor;
      _hasMore(page.hasMore);
    } catch (recoveryError) {
      if (!isClosed) _setPaginationError(recoveryError);
    } finally {
      _recoveringFromInvalidCursor = false;
    }
  }

  void _setPaginationError(Object e) {
    setError(e is AppException ? e.userMessage : 'Failed to load more items');
  }

  void _disposeCursorPagination() {
    items.close();
    _hasMore.close();
    _isLoadingMore.close();
  }
}

// =========================================================================
// SCROLL CONTROLLER
// =========================================================================

mixin ScrollableController on BaseController {
  ScrollController? _scrollController;
  final RxDouble scrollOffset = 0.0.obs;
  bool _scrollDisposed = false;

  ScrollController get scrollController => _scrollController!;

  void initScrollController() {
    _scrollController = ScrollController();
    _scrollController!.addListener(_handleScroll);
    _scrollDisposed = false;
    registerDisposer(_disposeScrollController);
  }

  void _handleScroll() {
    if (_scrollDisposed) return;
    scrollOffset.value =
        _scrollController!.offset.clamp(0.0, double.infinity);
  }

  void scrollToTop({bool animate = true}) {
    if (_scrollDisposed || _scrollController == null) return;
    if (!_scrollController!.hasClients) return;
    if (animate) {
      _scrollController!.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController!.jumpTo(0);
    }
  }

  void _disposeScrollController() {
    if (_scrollDisposed) return;
    _scrollDisposed = true;
    _scrollController?.removeListener(_handleScroll);
    _scrollController?.dispose();
    _scrollController = null;
    scrollOffset.close();
  }
}

// =========================================================================
// SAVABLE (forms)
// =========================================================================

mixin SavableController on BaseController {
  final RxBool _isSaving = false.obs;

  bool get isSaving => _isSaving.value;

  void initSavable() {
    registerDisposer(_disposeSavable);
  }

  /// Returns `true` on success, `false` otherwise.
  Future<bool> handleSaveOperation<T>(
    Future<T> Function() operation, {
    String? errorMessage,
    void Function()? onSuccess,
    void Function(Object error)? onError,
  }) async {
    if (isClosed || _isSaving.value) return false;
    _isSaving(true);
    clearError();
    try {
      await operation();
      if (!isClosed) onSuccess?.call();
      return true;
    } catch (e, stackTrace) {
      if (!isClosed) {
        final message = e is AppException
            ? e.userMessage
            : (errorMessage ?? 'Failed to save. Please try again.');
        setError(message);
        onError?.call(e);
      }
      if (e is! AppException) {
        Log.error('Save operation failed', e, stackTrace);
      }
      return false;
    } finally {
      if (!isClosed) _isSaving(false);
    }
  }

  void _disposeSavable() {
    _isSaving.close();
  }
}

// =========================================================================
// SEARCHABLE
// =========================================================================

mixin SearchableController on BaseController {
  final RxString searchQuery = ''.obs;

  bool get hasSearchQuery => searchQuery.value.isNotEmpty;

  void initSearchable() {
    registerDisposer(_disposeSearchable);
  }

  void updateSearchQuery(String query) => searchQuery.value = query;
  void clearSearchQuery() => searchQuery.value = '';

  void _disposeSearchable() {
    searchQuery.close();
  }
}
