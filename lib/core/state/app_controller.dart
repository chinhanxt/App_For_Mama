import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/daily_item_total.dart';
import '../models/menu_item_model.dart';
import '../models/report_models.dart';
import '../repositories/accounting_repository.dart';
import '../services/auth_service.dart';
import '../services/pin_service.dart';
import '../services/report_export_service.dart';
import '../services/report_service.dart';
import '../utils/business_date.dart';
import '../utils/string_utils.dart';

enum AppTab { home, entry, reports, menu }

enum ReportRange { day, month, year }

class AppController extends ChangeNotifier {
  AppController({
    required this.authService,
    required this.pinService,
    required this.repository,
    required this.reportService,
    required this.exportService,
  });

  final AuthService authService;
  final PinService pinService;
  final AccountingRepository repository;
  final ReportService reportService;
  final ReportExportService exportService;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<MenuItemModel>>? _menuSubscription;
  StreamSubscription<Map<String, DailyItemTotal>>? _dailyTotalsSubscription;

  bool isInitializing = true;
  bool isBusy = false;
  bool isUnlocked = false;
  User? currentUser;
  AppTab currentTab = AppTab.home;
  ReportRange reportRange = ReportRange.day;
  DateTime selectedDate = BusinessDate.normalize(DateTime.now());
  String statusMessage = '';
  String errorMessage = '';
  String menuSearch = '';
  String entrySearch = '';
  bool showArchived = false;
  String? pendingEntryFocusItemId;

  static const List<String> predefinedCategories = [
    'KHAI VỊ & NỘM',
    'RAU & MÓN XÀO',
    'MÓN THỦY HẢI SẢN',
    'ĐẶC SẢN & ĐỒ CUỐN',
    'CÁC MÓN GÀ',
    'LẨU',
    'TOPPING',
    'CƠM & CANH',
    'Khác'
  ];

  String? entrySelectedCategory;
  String? menuSelectedCategory;
  List<MenuItemModel> allMenuItems = const [];
  Map<String, DailyItemTotal> dailyTotals = const {};
  List<ReportEntry> reportEntries = const [];

  Future<void> initialize() async {
    _authSubscription = authService.authStateChanges().listen(_onAuthChanged);
    await _onAuthChanged(authService.currentUser);
  }

  Future<void> _onAuthChanged(User? user) async {
    isInitializing = true;
    currentUser = user;
    isUnlocked = false;
    errorMessage = '';

    if (user != null && !authService.isOwner(user)) {
      errorMessage = 'Tài khoản này không được phép mở dữ liệu của bạn.';
      await authService.signOut();
      currentUser = null;
      isInitializing = false;
      notifyListeners();
      return;
    }

    if (user == null) {
      _menuSubscription?.cancel();
      _dailyTotalsSubscription?.cancel();
      allMenuItems = const [];
      dailyTotals = const {};
      reportEntries = const [];
    } else {
      try {
        await repository.ensureOwnerProfile(
          email: user.email ?? AppConfig.ownerEmail,
        );
        _subscribeToMenu();
        _subscribeToDailyTotals(selectedDate);

        // Auto-import if menu is empty after a short delay for sync
        Future.delayed(const Duration(seconds: 3), () async {
          if (allMenuItems.isEmpty && !isBusy) {
            await importMenuFromData();
          }
        });
      } catch (error) {
        errorMessage = _mapLoadError(error);
      }
    }

    isInitializing = false;
    notifyListeners();
  }

  Future<void> signIn(String password) async {
    await _runBusy(() async {
      errorMessage = '';
      await authService.signInOwner(password.trim());
      statusMessage = 'Đăng nhập xong, mình mở khóa tiếp nhé.';
    }, onError: 'Không đăng nhập được. Kiểm tra mật khẩu Firebase nhé.');
  }

  void unlock(String pin) {
    if (pinService.verify(pin)) {
      isUnlocked = true;
      statusMessage = '';
      errorMessage = '';
      notifyListeners();
      return;
    }
    errorMessage = 'Mã mở app chưa đúng rồi.';
    notifyListeners();
  }

  Future<void> signOut() async {
    await _runBusy(() async {
      await authService.signOut();
      statusMessage = 'Đã đăng xuất.';
    }, onError: 'Chưa đăng xuất được lúc này.');
  }

  void _subscribeToMenu() {
    _menuSubscription?.cancel();
    _menuSubscription = repository.menuItemsStream().listen((items) {
      allMenuItems = items;
      loadReports();
      notifyListeners();
    });
  }

  void _subscribeToDailyTotals(DateTime date) {
    _dailyTotalsSubscription?.cancel();
    _dailyTotalsSubscription =
        repository.dailyTotalsStream(date).listen((totals) {
      dailyTotals = totals;
      loadReports();
      notifyListeners();
    });
  }

  Future<void> loadReports() async {
    // Only fetch monthly/yearly reports once as they are large
    // Daily reports are built from current dailyTotals snapshot
    if (reportRange == ReportRange.day) {
      reportEntries = reportService.buildDayReport(dailyTotals);
      notifyListeners();
      return;
    }

    // Still fetch others but minimize re-loading
    try {
      switch (reportRange) {
        case ReportRange.month:
          final totals = await repository.fetchTotalsByMonth(
            BusinessDate.monthKey(selectedDate),
          );
          reportEntries = reportService.aggregate(totals);
        case ReportRange.year:
          final totals = await repository.fetchTotalsByYear(
            BusinessDate.yearKey(selectedDate),
          );
          reportEntries = reportService.aggregate(totals);
        default:
          break;
      }
      notifyListeners();
    } catch (_) {}
  }

  List<MenuItemModel> get visibleMenuItems {
    var items = allMenuItems;
    if (!showArchived) {
      items = items.where((item) => item.isActive).toList();
    }
    if (menuSelectedCategory != null) {
      items = items.where((item) => item.category == menuSelectedCategory).toList();
    }

    final query = StringUtils.removeDiacritics(menuSearch.trim());
    if (query.isEmpty) {
      items.sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        if (order != 0) return order;
        return a.name.compareTo(b.name);
      });
      return items;
    }

    final filtered = items.where((item) {
      return StringUtils.removeDiacritics(item.name).contains(query);
    }).toList();

    filtered.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      if (order != 0) return order;
      return a.name.compareTo(b.name);
    });
    return filtered;
  }

  List<EntryItemView> get entryItems {
    var items = allMenuItems.where((item) => item.isActive);
    if (entrySelectedCategory != null) {
      items = items.where((item) => item.category == entrySelectedCategory);
    }
    
    return reportService.buildEntryItems(
      menuItems: items.toList(),
      totals: dailyTotals,
      query: entrySearch,
    );
  }

  List<String> get categories {
    final menuCats = allMenuItems
        .where((item) => item.isActive)
        .map((item) => item.category)
        .toSet();
    
    final allCats = {...predefinedCategories, ...menuCats}.toList();
    allCats.sort();
    return allCats;
  }

  void setEntrySelectedCategory(String? category) {
    entrySelectedCategory = category;
    notifyListeners();
  }

  void setMenuSelectedCategory(String? category) {
    menuSelectedCategory = category;
    notifyListeners();
  }

  int get todayTotalCount =>
      dailyTotals.values.fold(0, (total, item) => total + item.quantity);

  String get reportTitle {
    switch (reportRange) {
      case ReportRange.day:
        return 'Báo cáo ngày ${BusinessDate.fullLabel(selectedDate)}';
      case ReportRange.month:
        return 'Báo cáo tháng ${BusinessDate.monthLabel(selectedDate)}';
      case ReportRange.year:
        return 'Báo cáo năm ${BusinessDate.yearLabel(selectedDate)}';
    }
  }

  Future<void> exportCurrentReport() async {
    if (reportEntries.isEmpty) {
      errorMessage = 'Không có dữ liệu để xuất báo cáo.';
      notifyListeners();
      return;
    }

    await _runBusy(() async {
      final dateStr = BusinessDate.fullLabel(selectedDate).replaceAll('/', '_');
      final typeStr = reportRange == ReportRange.day 
          ? 'ngay' 
          : (reportRange == ReportRange.month ? 'thang' : 'nam');
      
      final fileName = 'bao_cao_${typeStr}_$dateStr.pdf';
      
      await exportService.exportToPDF(
        entries: reportEntries,
        title: reportTitle,
        fileName: fileName,
      );
      statusMessage = 'Đã xuất và chuẩn bị chia sẻ báo cáo.';
    }, onError: 'Chưa xuất được báo cáo PDF lúc này.');
  }

  Future<void> saveMenuItem({
    String? id,
    required String name,
    String unit = '',
    String category = 'Khác',
  }) async {
    await _runBusy(() async {
      final trimmedName = name.trim();
      final trimmedUnit = unit.trim();
      if (trimmedName.isEmpty) {
        throw StateError('Tên món không được để trống.');
      }

      final existing = allMenuItems.where((item) => item.id == id).firstOrNull;
      final sortOrder = existing?.sortOrder ?? allMenuItems.length;
      final model =
          (existing ??
                  MenuItemModel.create(
                    id: id ?? '',
                    name: trimmedName,
                    unit: trimmedUnit,
                    sortOrder: sortOrder,
                    category: category,
                  ))
              .copyWith(
                name: trimmedName,
                unit: trimmedUnit,
                isActive: existing?.isActive ?? true,
                category: category,
                searchName: trimmedName.toLowerCase(),
                sortOrder: sortOrder,
                updatedAt: DateTime.now(),
              );

      await repository.saveMenuItem(model);
      statusMessage = '';
    }, onError: 'Chưa lưu được món lúc này.');
  }

  Future<void> importMenuFromData() async {
    final data = {
      'KHAI VỊ & NỘM': [
        'Ngô chiên', 'Khoai tây chiên', 'Nộm rau càng cua bắp bò',
        'Nộm củ hũ dừa tôm thịt', 'Nộm hoa điên điển tôm thịt',
        'Nộm hoa chuối tai lợn', 'Nộm xoài khô cá lóc'
      ],
      'RAU & MÓN XÀO': [
        'Mướp đắng xào trứng', 'Đậu bắp luộc chấm chao', 'Củ quả kho quẹt',
        'Rau muống xào tỏi', 'Cơm cháy kho quẹt'
      ],
      'MÓN THỦY HẢI SẢN': [
        'Tôm nướng muối ớt', 'Cá kèo nướng muối ớt', 'Cá thác lác rút xương chiên',
        'Cá tầm rang muối', 'Mực sữa hấp', 'Mực chiên bơ'
      ],
      'ĐẶC SẢN & ĐỒ CUỐN': [
        'Bánh tráng phơi sương', 'Nhân bánh tráng', 'Bánh xèo Nam Bộ',
        'Bò nướng mỡ chài', 'Nhân bò nướng', 'Bê hấp cuốn bánh tráng',
        'Nhân bê hấp', 'Thịt quay cuốn', 'Bánh tráng'
      ],
      'CÁC MÓN GÀ': [
        'Gà rang muối', 'Gà hấp hành', 'Đùi gà rán', 'Gà rán'
      ],
      'LẨU': [
        'Lẩu cá kèo 2 người', 'Lẩu cá kèo 3–5 người', 'Nước lẩu không cá',
        'Lẩu mắm 2 người', 'Lẩu mắm 4 người', 'Nước lẩu mắm',
        'Lẩu thập cẩm 2 người', 'Lẩu thập cẩm 3–5 người', 'Nước lẩu thập cẩm',
        'Lẩu riêu cua bắp bò', 'Nước lẩu riêu cua bắp bò', 'Lẩu gà nấm',
        'Lẩu gà lá giang', 'Lẩu uyên ương', 'Lẩu đầu cá hồi 2 người',
        'Lẩu đầu cá hồi 3–5 người', 'Lẩu cá tầm 2 người', 'Lẩu cá tầm 3–5 người',
        'Lẩu hải sản 2 người', 'Lẩu hải sản 3–5 người', 'Nước lẩu hải sản'
      ],
      'TOPPING': [
        'Bắp bò ta', 'Ba chỉ bò', 'Gầu bò', 'Sụn'
      ],
      'CƠM & CANH': [
        'Cá bông lau kho tộ', 'Cá kèo kho tộ', 'Ba chỉ rang', 'Trứng tráng',
        'Canh chua miền Tây', 'Canh cải nấu thịt', 'Canh chua thịt', 'Cơm trắng',
        'Cơm rang trứng'
      ],
    };

    await _runBusy(() async {
      int count = 0;
      for (final entry in data.entries) {
        for (final itemName in entry.value) {
          await repository.saveMenuItem(MenuItemModel.create(
            id: '',
            name: itemName,
            unit: '',
            sortOrder: count++,
            category: entry.key,
          ));
        }
      }
      statusMessage = 'Đã cập nhật thực đơn thành công.';
    }, onError: 'Chưa nạp thực đơn mẫu được.');
  }

  Future<void> toggleArchive(MenuItemModel item) async {
    await _runBusy(() async {
      await repository.setMenuItemActive(item.id, !item.isActive);
      statusMessage = '';
    }, onError: 'Chưa đổi trạng thái món được.');
  }

  Future<void> deleteMenuItem(MenuItemModel item) async {
    await _runBusy(() async {
      await repository.deleteMenuItem(item.id);
      statusMessage = '';
    }, onError: 'Chưa xóa được món lúc này.');
  }



  Future<void> setSelectedDate(DateTime date) async {
    final normalizedDate = BusinessDate.normalize(date);
    final today = BusinessDate.normalize(DateTime.now());
    if (normalizedDate.isAfter(today)) {
      errorMessage = 'Dữ liệu tương lai thì mình chưa biết trước được nè.';
      notifyListeners();
      return;
    }
    
    selectedDate = normalizedDate;
    _subscribeToDailyTotals(selectedDate);
  }

  void setTab(AppTab tab) {
    currentTab = tab;
    notifyListeners();
  }

  Future<void> setReportRange(ReportRange value) async {
    reportRange = value;
    await _runBusy(
      () async {
        await loadReports();
      },
      onError: 'Chưa đổi kiểu báo cáo được.',
      showLoader: false,
    );
  }

  void setEntrySearch(String value) {
    entrySearch = value;
    notifyListeners();
  }

  void openEntryForItem(String itemId) {
    pendingEntryFocusItemId = itemId;
    entrySearch = '';
    entrySelectedCategory = null;
    currentTab = AppTab.entry;
    notifyListeners();
  }

  void consumePendingEntryFocus() {
    pendingEntryFocusItemId = null;
  }

  void setMenuSearch(String value) {
    menuSearch = value;
    notifyListeners();
  }

  void setShowArchived(bool value) {
    showArchived = value;
    notifyListeners();
  }

  Future<void> changeQuantity(MenuItemModel item, int delta) async {
    final current = dailyTotals[item.id]?.quantity ?? 0;
    await setQuantity(item, current + delta);
  }

  Future<void> setQuantity(MenuItemModel item, int quantity) async {
    final nextValue = max(0, quantity);
    // Optimistic Update
    final nextTotals = Map<String, DailyItemTotal>.from(dailyTotals);
    if (nextValue == 0) {
      nextTotals.remove(item.id);
    } else {
      nextTotals[item.id] = DailyItemTotal(
        id: BusinessDate.docId(selectedDate, item.id),
        dateKey: BusinessDate.dateKey(selectedDate),
        monthKey: BusinessDate.monthKey(selectedDate),
        yearKey: BusinessDate.yearKey(selectedDate),
        itemId: item.id,
        itemNameSnapshot: item.name,
        unitSnapshot: item.unit,
        quantity: nextValue,
        updatedAt: DateTime.now(),
      );
    }
    dailyTotals = nextTotals;
    if (reportRange == ReportRange.day) {
      reportEntries = reportService.buildDayReport(dailyTotals);
    }
    notifyListeners();

    // Call API without loader for smooth feel
    await _runBusy(
      () async {
        await repository.upsertDailyTotal(
          businessDate: selectedDate,
          item: item,
          quantity: nextValue,
        );
      },
      onError: 'Chưa lưu được số lượng mới.',
      showLoader: false,
    );
  }

  Future<void> _runBusy(
    Future<void> Function() action, {
    required String onError,
    bool showLoader = true,
  }) async {
    if (showLoader) {
      isBusy = true;
      notifyListeners();
    }
    try {
      errorMessage = '';
      await action();
    } catch (error) {
      if (error is StateError) {
        errorMessage = error.message.toString();
      } else if (error is FirebaseException) {
        errorMessage = _mapFirebaseActionError(error, fallback: onError);
      } else {
        errorMessage = onError;
      }
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  String _mapLoadError(Object error) {
    if (error is FirebaseException &&
        error.plugin == 'cloud_firestore' &&
        error.code == 'failed-precondition') {
      return 'Firestore đang thiếu index cho một truy vấn. Mình đã bỏ qua lỗi này để app vẫn vào được, bạn tạo index trong Firebase Console rồi mở lại app nhé.';
    }
    return 'Chưa tải dữ liệu được lúc khởi động.';
  }

  String _mapFirebaseActionError(
    FirebaseException error, {
    required String fallback,
  }) {
    if (error.plugin == 'cloud_firestore' &&
        error.code == 'failed-precondition') {
      return 'Firestore đang thiếu index cho truy vấn danh sách món.';
    }
    if (error.code == 'permission-denied') {
      return 'Tài khoản hiện tại không có quyền ghi dữ liệu này.';
    }
    if (error.code == 'unavailable') {
      return 'Firestore tạm thời không phản hồi. Thử lại giúp mình nhé.';
    }
    return fallback;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _menuSubscription?.cancel();
    _dailyTotalsSubscription?.cancel();
    super.dispose();
  }
}

extension FirstOrNullExtension<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
