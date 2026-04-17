import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onlya_english/app/themes/theme.dart';
import '../controllers/edit_infomation_controller.dart';

/**
 * Giao diện Chỉnh sửa Thông tin Cá nhân (EditInfomationView).
 * Sử dụng phong cách thiết kế hiện đại (Glassmorphism) với hiệu ứng làm mờ và gradient.
 * Cho phép người dùng cập nhật: Ảnh đại diện (placeholder), Họ tên, Ngày sinh và Giới tính.
 */
class EditInfomationView extends StatelessWidget {
  final EditInfomationController controller =
      Get.put(EditInfomationController());

  // Các bộ điều khiển cho các trường nhập liệu văn bản
  final TextEditingController displayNameController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final List<String> genders = ['Nam', 'Nữ', 'Khác']; // Các tùy chọn giới tính

  EditInfomationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Cho phép body tràn lên phía sau AppBar
      appBar: AppBar(
        title: Text(
          'Hồ sơ cá nhân',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        ),
      ),
      body: Stack(
        children: [
          // 1. Lớp nền Gradient chìm đắm (Immersive Background)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A), // Slate 900
                  Color(0xFF1E1B4B), // Indigo 950
                  Color(0xFF312E81), // Indigo 900
                ],
              ),
            ),
          ),
          
          // 2. Nội dung chính
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 120, 24, 40),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  // Hiệu ứng làm mờ kính (Glassmorphism)
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Obx(() {
                        // Tự động điền dữ liệu hiện tại vào các ô nhập liệu
                        displayNameController.text = controller.displayName.value;
                        dateOfBirthController.text = controller.dateOfBirth.value;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Phần Hiển thị Ảnh đại diện (Avatar)
                            Center(
                              child: Stack(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.blueAccent.withOpacity(0.5), width: 2),
                                    ),
                                    child: CircleAvatar(
                                      radius: 45,
                                      backgroundColor: Colors.white.withOpacity(0.1),
                                      child: const Icon(Icons.person_rounded, size: 50, color: Colors.white70),
                                    ),
                                  ),
                                  // Nút chụp ảnh (Camera icon overlay)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                                      child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),

                            // --- Trường Nhập Họ và Tên ---
                            _buildLabel('Họ và tên'),
                            Obx(() => _buildTextField(
                              controller: displayNameController,
                              hint: 'Nhập họ và tên',
                              icon: Icons.person_outline_rounded,
                              errorText: controller.nameError.value.isEmpty ? null : controller.nameError.value,
                              onChanged: (val) {
                                if (controller.nameError.value.isNotEmpty) {
                                  controller.nameError.value = '';
                                }
                              },
                            )),
                            const SizedBox(height: 20),

                            // --- Trường Chọn Ngày Sinh ---
                            _buildLabel('Ngày sinh'),
                            _buildTextField(
                              controller: dateOfBirthController,
                              hint: 'Chọn ngày sinh',
                              icon: Icons.cake_outlined,
                              readOnly: true,
                              onTap: () async {
                                // Hiển thị hộp thoại chọn ngày (Date Picker)
                                DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now(),
                                  helpText: 'Chọn ngày sinh',
                                  locale: const Locale('vi', 'VN'),
                                  builder: (context, child) => Theme(
                                    data: ThemeData.dark().copyWith(
                                      colorScheme: const ColorScheme.dark(
                                        primary: Colors.blueAccent,
                                        onPrimary: Colors.white,
                                        surface: Color(0xFF1E293B),
                                        onSurface: Colors.white,
                                      ),
                                    ),
                                    child: child!,
                                  ),
                                );
                                if (pickedDate != null) {
                                  String formattedDate = DateFormat('dd/MM/yyyy').format(pickedDate);
                                  dateOfBirthController.text = formattedDate;
                                  controller.dateOfBirth.value = formattedDate;
                                }
                              },
                            ),
                            const SizedBox(height: 20),

                            // --- Trường Chọn Giới tính ---
                            _buildLabel('Giới tính'),
                            _buildDropdownField(),

                            const SizedBox(height: 40),

                            // --- Nút Cập nhật Hồ sơ ---
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF6366F1).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    controller.updateUserInfo(
                                      displayNameController.text,
                                      dateOfBirthController.text,
                                      controller.sex.value,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                  child: Text(
                                    'Cập nhật hồ sơ',
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /**
   * Widget thành phần: Nhãn tiêu đề cho các trường nhập liệu.
   */
  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white70,
        ),
      ),
    );
  }

  /**
   * Widget thành phần: Ô nhập liệu văn bản được tùy chỉnh giao diện.
   */
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool readOnly = false,
    VoidCallback? onTap,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.outfit(color: Colors.white38, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.blueAccent.withOpacity(0.7), size: 22),
        errorText: errorText,
        errorStyle: GoogleFonts.outfit(color: Colors.redAccent, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
    );
  }

  /**
   * Widget thành phần: Ô chọn giới tính (Dropdown).
   */
  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      value: controller.sex.value.isNotEmpty ? controller.sex.value : null,
      dropdownColor: const Color(0xFF1E293B),
      style: GoogleFonts.outfit(color: Colors.white, fontSize: 16),
      icon: const Icon(Icons.expand_more_rounded, color: Colors.white38),
      decoration: InputDecoration(
        hintText: 'Chọn giới tính',
        hintStyle: GoogleFonts.outfit(color: Colors.white38, fontSize: 14),
        prefixIcon: Icon(Icons.transgender_rounded, color: Colors.blueAccent.withOpacity(0.7), size: 22),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
      items: genders.map((String gender) {
        return DropdownMenuItem<String>(
          value: gender,
          child: Text(gender),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) controller.sex.value = value;
      },
    );
  }
}
