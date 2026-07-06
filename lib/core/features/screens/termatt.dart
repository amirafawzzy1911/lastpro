import 'package:flutter/material.dart';
import 'package:ahmed/core/features/screens/lectures_screen.dart';
import 'package:ahmed/core/features/screens/weekly_schedule_screen.dart';
import 'package:ahmed/core/features/screens/menu.dart';
import 'package:ahmed/core/features/widgets/header_background.dart';
import 'package:ahmed/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class TermAttendancePage extends StatefulWidget {
  const TermAttendancePage({super.key});

  @override
  State<TermAttendancePage> createState() => _TermAttendancePageState();
}

class _TermAttendancePageState extends State<TermAttendancePage> {
  final ApiService _apiService = ApiService();
  List<dynamic> _allRecords = [];
  List<dynamic> _modules = [];
  bool _isLoading = true;
  
  String? _selectedModuleId;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentId = prefs.getString('student_id') ?? "";
      final classId = prefs.getString('student_class_id');
      
      if (studentId.isNotEmpty) {
        final results = await Future.wait([
          _apiService.getAttendanceHistory(studentId),
          _apiService.getModules(classId: classId),
        ]);
        
        if (mounted) {
          setState(() {
            _allRecords = results[0];
            _modules = results[1];
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading attendance data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredRecords {
    return _allRecords.where((record) {
      if (_selectedModuleId != null) {
        final recModuleId = (record['session']?['moduleId'] ?? 
                             record['session']?['module']?['id'] ?? 
                             record['moduleId'])?.toString();
        if (recModuleId != _selectedModuleId) return false;
      }

      if (record['timestamp'] != null || record['date'] != null) {
        final dt = DateTime.tryParse(record['timestamp'] ?? record['date'] ?? "");
        if (dt != null) {
          if (_startDate != null) {
            final start = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
            if (dt.isBefore(start)) return false;
          }
          if (_endDate != null) {
            final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
            if (dt.isAfter(end)) return false;
          }
        }
      }
      return true;
    }).toList();
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Color(0xFF6F6AA8))), child: child!),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgGray = Color(0xFFF8F9FB);
    const textDark = Color(0xFF32324D);
    const textLight = Color(0xFF9EA1B5);
    
    final filtered = _filteredRecords;
    int present = filtered.where((r) => r['status']?.toString().toUpperCase() == 'PRESENT' || r['status']?.toString().toUpperCase() == 'ATTENDED').length;
    int total = filtered.length;
    int absent = total - present;
    double rate = total > 0 ? (present / total) * 100 : 0.0;

    return Scaffold(
      backgroundColor: bgGray,
      body: Stack(
        children: [
          const HeaderBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: Row(
                    children: [
                      GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 22)),
                      const SizedBox(width: 12),
                      const Text('Term Attendance', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                Expanded(
                  child: _isLoading 
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF9091B6)))
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        children: [
                          const SizedBox(height: 20),
                          
                          // 1. Subject Dropdown (Restored as requested)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF9EA1B5).withValues(alpha: 0.8), 
                              borderRadius: BorderRadius.circular(12)
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedModuleId,
                                hint: const Text("Select Subject", style: TextStyle(color: Colors.white, fontSize: 15)),
                                dropdownColor: const Color(0xFF9EA1B5),
                                icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                                isExpanded: true,
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text("All Subjects")),
                                  ..._modules.map((m) => DropdownMenuItem(
                                    value: m['id']?.toString(), 
                                    child: Text(m['name'] ?? "Subject", style: const TextStyle(color: Colors.white))
                                  ))
                                ],
                                onChanged: (val) => setState(() => _selectedModuleId = val),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // 2. Date Range Filter
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: const Color(0xFFE8E9F3), borderRadius: BorderRadius.circular(16)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Filter by Date Range", style: TextStyle(color: textLight, fontSize: 13, fontWeight: FontWeight.w500)),
                                const SizedBox(height: 12),
                                GestureDetector(
                                  onTap: _selectDateRange,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 14, color: Color(0xFF6F6AA8)),
                                        const SizedBox(width: 10),
                                        Text(
                                          _startDate == null ? "Select Date Range" : "${DateFormat('MMM d').format(_startDate!)} - ${DateFormat('MMM d').format(_endDate!)}",
                                          style: const TextStyle(fontSize: 13, color: textDark, fontWeight: FontWeight.w500),
                                        ),
                                        const Spacer(),
                                        const Icon(Icons.tune, size: 16, color: Colors.grey),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // 3. Attendance Overview Card
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(color: const Color(0xFFB4B4CC), borderRadius: BorderRadius.circular(16)),
                            child: Column(
                              children: [
                                const Text("Attendance Overview", style: TextStyle(color: Colors.white, fontSize: 14)),
                                const SizedBox(height: 12),
                                Text("${rate.toStringAsFixed(1)}%", style: const TextStyle(fontSize: 44, color: Colors.white, fontWeight: FontWeight.bold)),
                                const Text("Overall Attendance Rate", style: TextStyle(color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _statMini("$total", "Total Classes"),
                                    _statMini("$present", "Present"),
                                    _statMini("$absent", "Absent"),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 30),
                          
                          // 4. Attendance History List
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Attendance History", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark)),
                              Text("${filtered.length} records", style: const TextStyle(color: textLight, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (filtered.isEmpty && !_isLoading)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.0),
                                child: Column(
                                  children: [
                                    Icon(Icons.history_toggle_off, size: 64, color: Color(0xFFB4B4CC)),
                                    SizedBox(height: 16),
                                    Text("No records found", style: TextStyle(color: Color(0xFF9EA1B5), fontSize: 16)),
                                  ],
                                ),
                              ),
                            ),
                          ...filtered.map((r) => _attendanceCard(r)),
                          const SizedBox(height: 120),
                        ],
                      ),
                ),
              ],
            ),
          ),
          
          // Bottom Nav
          Positioned(
            left: 20, right: 20, bottom: 30,
            child: Container(
              height: 68,
              decoration: BoxDecoration(color: const Color(0xFF9091B6), borderRadius: BorderRadius.circular(34)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _navIcon(Icons.home_outlined, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LecturesScreen()))),
                  _navIcon(Icons.calendar_today_outlined, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WeeklyScheduleScreen()))),
                  // _navIcon(Icons.notifications_none, onTap: null), // Disabled Notifications
                  _navIcon(Icons.menu, isActive: true, onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MenuPage()))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statMini(String val, String label) {
    return Column(
      children: [
        Container(
          width: 55, height: 65,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 4),
              Text(label.split(' ').first, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 8)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 9)),
      ],
    );
  }

  Widget _attendanceCard(dynamic record) {
    final status = record['status']?.toString().toUpperCase() ?? "";
    final bool present = status == 'PRESENT' || status == 'ATTENDED';
    final String subject = record['session']?['module']?['name'] ?? record['session']?['name'] ?? "Subject";
    final dt = DateTime.tryParse(record['timestamp'] ?? "");
    final dateStr = dt != null ? DateFormat('EEEE, MMM d, yyyy').format(dt) : "";
    final timeStr = dt != null ? DateFormat('hh:mm a').format(dt) : "";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: present ? const Color(0xFFF1F9F1) : const Color(0xFFFDF1F1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: present ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF32324D))),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_month, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(dateStr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(width: 12),
                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(timeStr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: present ? const Color(0xFF8DC48D) : const Color(0xFFE78383), borderRadius: BorderRadius.circular(15)),
            child: Text(present ? "Present" : "Absent", style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _navIcon(IconData icon, {bool isActive = false, VoidCallback? onTap}) {
    return GestureDetector(onTap: onTap, child: Icon(icon, color: isActive ? Colors.white : Colors.white70, size: 28));
  }
}
