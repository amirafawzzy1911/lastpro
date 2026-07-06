import 'package:flutter/material.dart';
import 'package:ahmed/core/features/screens/change_password_screen.dart';
import 'package:ahmed/core/features/widgets/header_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/api_service.dart';
import '../../../models/student.dart';

class MyProfile extends StatefulWidget {
  const MyProfile({super.key});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    // 1. تحميل البيانات من الكاش فوراً لفتح الصفحة بدون تأخير
    final prefs = await SharedPreferences.getInstance();
    final cachedName = prefs.getString('student_name') ?? "";
    final cachedId = prefs.getString('student_id') ?? "";
    final cachedCode = prefs.getString('student_code') ?? "";
    final cachedEmail = prefs.getString('user_email') ?? "";
    final cachedPhone = prefs.getString('user_phone') ?? "";

    if (mounted) {
      setState(() {
        _nameController.text = cachedName;
      //  _idController.text = cachedId;//
        _codeController.text = cachedCode;
        _emailController.text = cachedEmail;
        _phoneController.text = cachedPhone;
        
        // إذا كان هناك بيانات مخزنة، نفتح الصفحة فوراً ونخفي علامة التحميل
        if (cachedName.isNotEmpty) {
          _isLoading = false;
        }
      });
    }

    // 2. تحديث البيانات من السيرفر في الخلفية لضمان دقتها
    try {
      String? studentId = prefs.getString('student_id');
      Student? student;
      
      if (studentId != null && studentId.isNotEmpty) {
        final data = await _apiService.getStudentProfile(studentId);
        student = Student.fromJson(data);
      } else {
        student = await _apiService.getCurrentUser();
      }

      if (student != null && mounted) {
        setState(() {
          _nameController.text = student!.fullName;
          _idController.text = student.id;
          _codeController.text = student.studentCode;
          _emailController.text = student.email;
          _phoneController.text = student.phone ?? "";
          _isLoading = false;
        });
        
        // تحديث الكاش بالبيانات الجديدة
        await prefs.setString('student_name', student.fullName);
        await prefs.setString('student_id', student.id);
        await prefs.setString('student_code', student.studentCode);
        if (student.email.isNotEmpty) await prefs.setString('user_email', student.email);
        if (student.phone != null) await prefs.setString('user_phone', student.phone!);
      }
    } catch (e) {
      debugPrint("Error refreshing profile in background: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Stack(
        children: [
          const HeaderBackground(),
          SafeArea(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 40),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Icon(Icons.person_outline, color: Colors.white, size: 32),
                            const SizedBox(width: 12),
                            const Text(
                              "My Profile",
                              style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const Text(
                          'View your academic profile details',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Column(
                    children: [
                      const CircleAvatar(
                        radius: 45,
                        backgroundColor: Color(0xffe6e6e6),
                        child: Icon(Icons.person, size: 45, color: Color(0xFF9091B6)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _nameController.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Text("Student", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [BoxShadow(blurRadius: 15, color: Colors.black12, offset: Offset(0, 5))],
                    ),
                    child: Column(
                      children: [
                        _infoField("Full Name", _nameController),
                        _infoField("Student Code", _codeController),
                      //  _infoField("Student ID (System)", _idController),//
                        _infoField("Email Address", _emailController),
                      //  _infoField("Phone Number", _phoneController),//
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordScreen()));
                        },
                        child: const Text("Change Password", style: TextStyle(color: Colors.black, fontSize: 16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF9EA1B5), fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            enabled: false,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xfff3f3f3),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            style: const TextStyle(color: Color(0xFF32324D), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
