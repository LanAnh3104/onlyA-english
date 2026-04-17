import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/**
 * Điều khiển logic cho hệ thống thông báo (NotificationController).
 * Quản lý việc nhận, hiển thị và tương tác với các thông báo của người dùng:
 * - Hỗ trợ cả thông báo cá nhân (Personal) và thông báo chung toàn hệ thống (Broadcast).
 * - Lắng nghe thay đổi dữ liệu thời gian thực từ Firestore.
 * - Quản lý trạng thái đã đọc/chưa đọc và đếm số lượng thông báo chưa xem.
 * - Hỗ trợ đánh dấu đọc từng cái hoặc toàn bộ thông báo.
 */
class NotificationController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Danh sách thông báo (phản ứng)
  var notifications = <Map<String, dynamic>>[].obs;
  // Số lượng thông báo chưa đọc
  var unreadCount = 0.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications(); // Bắt đầu lấy dữ liệu khi khởi tạo
  }

  /**
   * Thiết lập các bộ lắng nghe (Listeners) để lấy thông báo từ Firestore.
   * Kết hợp dữ liệu từ 2 nguồn: Thông báo riêng của user và Thông báo chung hệ thống.
   */
  void fetchNotifications() async {
    final user = _auth.currentUser;
    if (user == null) return;

    // 1. Lắng nghe thông báo cá nhân (Personal Notifications)
    _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      final personalList = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data; // Chứa thông tin như title, message, type, isRead
      }).toList();
      
      _mergeAndSortNotifications(personalList);
    });

    // 2. Lắng nghe thông báo quảng bá chung (Broadcast Notifications)
    _firestore
        .collection('broadcast_notifications')
        .orderBy('timestamp', descending: true)
        .limit(10) // Giới hạn 10 thông báo chung mới nhất
        .snapshots()
        .listen((snapshot) {
      final broadcastList = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        data['isBroadcast'] = true; // Đánh dấu là thông báo hệ thống
        return data;
      }).toList();
      
      _mergeAndSortNotifications(broadcastList);
    });
  }

  /**
   * Hợp nhất danh sách thông báo mới vào danh sách hiện tại và sắp xếp theo thời gian.
   * Đảm bảo không trùng lặp (dựa trên ID) và cập nhật số lượng chưa đọc.
   */
  void _mergeAndSortNotifications(List<Map<String, dynamic>> newList) {
    final currentList = List<Map<String, dynamic>>.from(notifications);
    for (var n in newList) {
      final index = currentList.indexWhere((item) => item['id'] == n['id']);
      if (index != -1) {
        currentList[index] = n; // Cập nhật nếu đã tồn tại
      } else {
        currentList.add(n); // Thêm mới nếu chưa có
      }
    }
    
    // Sắp xếp giảm dần theo thời gian (mới nhất lên đầu)
    currentList.sort((a, b) {
      final t1 = a['timestamp'] as Timestamp?;
      final t2 = b['timestamp'] as Timestamp?;
      if (t1 == null || t2 == null) return 0;
      return t2.compareTo(t1);
    });
    
    notifications.value = currentList;
    _updateUnreadCount(); // Cập nhật lại số lượng chưa đọc
  }

  /**
   * Gửi một thông báo cá nhân mới (Thường dùng cho các sự kiện hệ thống nội bộ).
   */
  Future<void> sendNotification(String title, String message, {String type = 'general'}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .add({
      'title': title,
      'message': message,
      'type': type,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }

  /**
   * Đánh dấu một thông báo là đã đọc.
   * Nếu là thông báo Broadcast, trạng thái được lưu tạm thời trên local.
   * Nếu là cá nhân, cập nhật trạng thái trực tiếp lên Firestore.
   */
  Future<void> markAsRead(String id) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final index = notifications.indexWhere((n) => n['id'] == id);
    if (index != -1) {
      final notification = notifications[index];
      
      // Xử lý thông báo Broadcast (Chỉ cập nhật trạng thái giao diện)
      if (notification['isBroadcast'] == true) {
        final current = List<Map<String, dynamic>>.from(notifications);
        current[index]['isRead'] = true;
        notifications.value = current;
        _updateUnreadCount();
        return;
      }
    }

    // Xử lý thông báo cá nhân (Cập nhật database)
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(id)
          .update({'isRead': true});
    } catch (e) {
      print('Lỗi khi đánh dấu đã đọc: $e');
    }
    
    _updateUnreadCount();
  }

  /**
   * Đánh dấu toàn bộ thông báo hiện có là đã đọc.
   */
  Future<void> markAllAsRead() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final unreadPersonal = notifications.where((n) => (n['isRead'] ?? false) == false && n['isBroadcast'] != true).toList();
    
    // Cập nhật local trước để UI mượt mà (Optimistic Update)
    final current = List<Map<String, dynamic>>.from(notifications);
    for (var i = 0; i < current.length; i++) {
      current[i]['isRead'] = true;
    }
    notifications.value = current;
    _updateUnreadCount();

    // Cập nhật Firebase ở nền cho các thông báo cá nhân
    for (var n in unreadPersonal) {
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(n['id'])
          .update({'isRead': true});
    }
  }

  /**
   * Tính toán lại số lượng thông báo chưa xem (isRead == false).
   */
  void _updateUnreadCount() {
    unreadCount.value = notifications.where((n) {
      final isRead = n['isRead'] ?? false;
      return isRead == false;
    }).length;
  }
}
