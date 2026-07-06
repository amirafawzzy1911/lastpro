import 'package:flutter/material.dart';
import 'package:ahmed/core/routing/route.dart';
import 'package:ahmed/services/api_service.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // للتحقق من المدخلات

  bool hidePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    // التحقق من صحة المدخلات أولاً قبل الاتصال بالسيرفر
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = ApiService();
      await apiService.login(_emailController.text.trim(), _passwordController.text.trim());
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signed in successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacementNamed(context, Routes.lectures);
      }
    } catch (e) {
      // 🛡️ معالجة الأخطاء بشكل ودود للمستخدم
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      
      // إذا كان الخطأ يتعلق بالاتصال
      if (errorMessage.contains('SocketException') || errorMessage.contains('Failed host lookup')) {
        errorMessage = 'تعذر الاتصال بالسيرفر، تأكد من اتصالك بالإنترنت.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      // ⚠️ استخدام SafeArea لحماية واجهة المستخدم من النتوءات في أجهزة iPhone الحديثة
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -160, // تم رفع الصورة قليلاً لضمان ظهور "الموجة" بشكل جميل في جميع الشاشات
              left: -400,
              right: -400,
              bottom: 0,
              child: Image.asset(
                'assets/Ateendo UI_Login.png',
                fit: BoxFit.cover,
              ),
            ),
  
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form( // إضافة Form لتفعيل الـ validation
                key: _formKey,
                child: ListView(
                  children: [
                    // حساب الارتفاع بشكل ديناميكي وفقاً لحجم الشاشة
                    SizedBox(height: MediaQuery.of(context).size.height * 0.18),

                    const Text(
                      "Sign In",
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "Sign in to your Registered Account.",
                      style: TextStyle(color: Colors.grey),
                    ),

                    const SizedBox(height: 40),

                    const Text("Email"),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        // فحص بسيط لصحة الإيميل
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value.trim())) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        border: UnderlineInputBorder(),
                        hintText: "user123@gmail.com",
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text("Password"),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: hidePassword,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.trim().length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        border: const UnderlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            hidePassword ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, Routes.forgotPass);
                        },
                        child: const Text(
                          "Forgot Password?", // تصحيح إملائي
                          style: TextStyle(color: Color(0xFF6F6AA8)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // ✅ تحسين الزر ليعمل مع تحميل الخلفية الثابتة
                    AbsorbPointer(
                      absorbing: _isLoading, // يمنع الضغط أثناء التحميل دون تغيير لون الزر
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _handleSignIn, // لا نحتاج وضع null هنا
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8D87C9),
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "Sign In",
                                  style: TextStyle(fontSize: 18, color: Colors.white),
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
