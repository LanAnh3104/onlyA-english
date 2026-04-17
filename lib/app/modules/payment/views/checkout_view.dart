import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/payment_controller.dart';

/**
 * Màn hình Thanh toán (CheckoutView).
 * Cho phép người dùng hoàn tất thủ tục nâng cấp tài khoản hoặc mua khóa học:
 * - Hiển thị tóm tắt các lợi ích khi nâng cấp Premium.
 * - Cho phép chọn phương thức thanh toán (chuyển khoản hoặc thẻ quốc tế).
 * - Hiển thị chi tiết bảng giá và tổng tiền sau khi giảm giá.
 * - Xử lý chuyển đổi linh hoạt giữa giao diện thanh toán và giao diện thông báo thành công.
 */
class CheckoutView extends GetView<PaymentController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Thanh toán', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary),
          onPressed: () => Get.back()
        ),
      ),
      body: Obx(() => controller.isPaymentSuccess.value 
        ? _buildSuccessState() // Hiển thị màn hình thành công nếu giao dịch hoàn tất
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCourseSummary(), // Tóm tắt gói Premium
                const SizedBox(height: 32),
                Text('Chọn phương thức thanh toán', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildPaymentMethod(Icons.account_balance_rounded, 'Chuyển khoản Ngân hàng (PayOS)', true),
                _buildPaymentMethod(Icons.credit_card_rounded, 'Thẻ quốc tế (Stripe)', false),
                const SizedBox(height: 48),
                _buildPriceSummary(), // Tóm tắt giá tiền
                const SizedBox(height: 32),
                _buildPayButton(context), // Nút hành động thanh toán
              ],
            ),
          )),
    );
  }

  /**
   * Giao diện hiển thị sau khi người dùng thanh toán thành công.
   */
  Widget _buildSuccessState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
            ),
            const SizedBox(height: 32),
            Text(
              'Thanh toán thành công!',
              style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Cảm ơn bạn đã tin tưởng OnlyA English. Gói Premium của bạn đã được kích hoạt thành công.',
              style: GoogleFonts.outfit(fontSize: 16, color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('HOÀN TẤT', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /**
   * Widget hiển thị tóm tắt quyền lợi của gói Premium.
   */
  Widget _buildCourseSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))]
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gói OnlyA Premium VIP', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Trở thành học viên ưu tú', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),
          _buildBenefitItem(Icons.smart_toy_rounded, 'Trò chuyện AI Buddy không giới hạn'),
          _buildBenefitItem(Icons.mic_external_on_rounded, 'Chấm điểm phát âm nâng cao'),
          _buildBenefitItem(Icons.ads_click_rounded, 'Loại bỏ hoàn toàn quảng cáo'),
          _buildBenefitItem(Icons.card_membership_rounded, 'Chứng chỉ hoàn thành khóa học'),
        ],
      ),
    );
  }

  /**
   * Widget hỗ trợ hiển thị từng dòng quyền lợi.
   */
  Widget _buildBenefitItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(width: 12),
          Text(text, style: GoogleFonts.outfit(fontSize: 14, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  /**
   * Widget hiển thị lựa chọn phương thức thanh toán.
   */
  Widget _buildPaymentMethod(IconData icon, String title, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isSelected ? AppTheme.primary : Colors.transparent, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: isSelected ? AppTheme.primary : Colors.grey, size: 24),
          const SizedBox(width: 16),
          Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          const Spacer(),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.primary),
        ],
      ),
    );
  }

  /**
   * Widget hiển thị chi tiết các khoản phí (Tạm tính, Giảm giá, Tổng cộng).
   */
  Widget _buildPriceSummary() {
    return Column(
      children: [
        _priceRow('Tạm tính', '499,000đ'),
        _priceRow('Giảm giá', '-100,000đ', isDiscount: true),
        const Divider(height: 32),
        _priceRow('Tổng cộng', '399,000đ', isTotal: true),
      ],
    );
  }

  /**
   * Widget hỗ trợ hiển thị dòng giá tiền.
   */
  Widget _priceRow(String label, String value, {bool isDiscount = false, bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isTotal ? 18 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(
            fontSize: isTotal ? 22 : 14, 
            fontWeight: FontWeight.bold,
            color: isDiscount ? Colors.red : (isTotal ? AppTheme.primary : AppTheme.textPrimary)
          )),
        ],
      ),
    );
  }

  /**
   * Nút bấm thực hiện lệnh thanh toán.
   */
  Widget _buildPayButton(BuildContext context) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: controller.isLoading.value ? null : () => controller.processPayment('premium_vip', 399000),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 5,
        ),
        child: controller.isLoading.value 
          ? const CircularProgressIndicator(color: Colors.white)
          : Text('THANH TOÁN NGAY', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white)),
      ),
    ));
  }
}
