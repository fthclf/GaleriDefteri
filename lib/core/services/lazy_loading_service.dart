import 'dart:async';

class LazyLoadingService<T> {
  final Future<List<T>> Function(int page, int pageSize) _loadData;
  final int _pageSize;
  
  List<T> _items = [];
  int _currentPage = 0;
  bool _isLoading = false;
  bool _hasMoreData = true;
  String? _error;
  
  final StreamController<LazyLoadingState<T>> _stateController = 
      StreamController<LazyLoadingState<T>>.broadcast();

  LazyLoadingService({
    required Future<List<T>> Function(int page, int pageSize) loadData,
    int pageSize = 20,
  }) : _loadData = loadData, _pageSize = pageSize;

  Stream<LazyLoadingState<T>> get stateStream => _stateController.stream;
  
  List<T> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get hasMoreData => _hasMoreData;
  String? get error => _error;
  bool get isEmpty => _items.isEmpty && !_isLoading;

  /// Load initial data
  Future<void> loadInitial() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    _currentPage = 0;
    _items.clear();
    _hasMoreData = true;
    
    _emitState();
    
    try {
      final newItems = await _loadData(_currentPage, _pageSize);
      _items.addAll(newItems);
      _hasMoreData = newItems.length == _pageSize;
      _currentPage++;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _hasMoreData = false;
    } finally {
      _isLoading = false;
      _emitState();
    }
  }

  /// Load next page of data
  Future<void> loadMore() async {
    if (_isLoading || !_hasMoreData) return;
    
    _isLoading = true;
    _error = null;
    _emitState();
    
    try {
      final newItems = await _loadData(_currentPage, _pageSize);
      _items.addAll(newItems);
      _hasMoreData = newItems.length == _pageSize;
      _currentPage++;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      _emitState();
    }
  }

  /// Refresh data (reload from beginning)
  Future<void> refresh() async {
    await loadInitial();
  }

  /// Insert item at beginning (for new items)
  void insertItem(T item) {
    _items.insert(0, item);
    _emitState();
  }

  /// Update existing item
  void updateItem(T item, bool Function(T) matcher) {
    final index = _items.indexWhere(matcher);
    if (index != -1) {
      _items[index] = item;
      _emitState();
    }
  }

  /// Remove item
  void removeItem(bool Function(T) matcher) {
    _items.removeWhere(matcher);
    _emitState();
  }

  /// Clear all data
  void clear() {
    _items.clear();
    _currentPage = 0;
    _hasMoreData = true;
    _error = null;
    _isLoading = false;
    _emitState();
  }

  void _emitState() {
    _stateController.add(LazyLoadingState<T>(
      items: List.unmodifiable(_items),
      isLoading: _isLoading,
      hasMoreData: _hasMoreData,
      error: _error,
    ));
  }

  void dispose() {
    _stateController.close();
  }
}

class LazyLoadingState<T> {
  final List<T> items;
  final bool isLoading;
  final bool hasMoreData;
  final String? error;

  const LazyLoadingState({
    required this.items,
    required this.isLoading,
    required this.hasMoreData,
    this.error,
  });

  bool get isEmpty => items.isEmpty && !isLoading;
  bool get hasError => error != null;
}

/// Widget helper for lazy loading lists
class LazyLoadingController<T> {
  final LazyLoadingService<T> _service;
  
  LazyLoadingController(this._service);
  
  Stream<LazyLoadingState<T>> get stream => _service.stateStream;
  
  Future<void> loadInitial() => _service.loadInitial();
  Future<void> loadMore() => _service.loadMore();
  Future<void> refresh() => _service.refresh();
  
  void insertItem(T item) => _service.insertItem(item);
  void updateItem(T item, bool Function(T) matcher) => _service.updateItem(item, matcher);
  void removeItem(bool Function(T) matcher) => _service.removeItem(matcher);
  
  void dispose() => _service.dispose();
}