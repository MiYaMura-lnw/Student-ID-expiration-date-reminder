import 'package:flutter/material.dart';

// 1. StudentCardModel: คลาสสำหรับเก็บข้อมูลบัตรนักศึกษาแต่ละใบ
class StudentCardModel {
  final String studentId;
  final String studentName;
  final String department;
  final DateTime expirationDate;

  StudentCardModel({
    required this.studentId,
    required this.studentName,
    required this.department,
    required this.expirationDate,
  });
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ใช้ Flutter (Material 3)
    return MaterialApp(
      title: 'Student ID Expiration Notifier',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const ExpirationNotifierScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ExpirationNotifierScreen extends StatefulWidget {
  const ExpirationNotifierScreen({super.key});

  @override
  State<ExpirationNotifierScreen> createState() => _ExpirationNotifierScreenState();
}

class _ExpirationNotifierScreenState extends State<ExpirationNotifierScreen> {
  // 2. Card List: รายการบัตรนักศึกษาทั้งหมด (เริ่มต้นด้วยข้อมูลตัวอย่าง)
  final List<StudentCardModel> _studentCards = [
    StudentCardModel(
      studentId: '6512345678',
      studentName: 'สมาร์ท ฟลัตเตอร์',
      department: 'วิศวกรรมซอฟต์แวร์',
      expirationDate: DateTime(2025, 12, 31), // ยังไม่หมดอายุ
    ),
    StudentCardModel(
      studentId: '6399001122',
      studentName: 'ทดสอบ หมดอายุ',
      department: 'บริหารธุรกิจ',
      expirationDate: DateTime(2024, 6, 15), // หมดอายุแล้ว (ใช้ปีปัจจุบันหรือปีที่ผ่านมา)
    ),
    StudentCardModel(
      studentId: '6455443322',
      studentName: 'ใกล้หมดอายุ (30 วัน)',
      department: 'นิเทศศาสตร์',
      // กำหนดให้เหลือประมาณ 30 วันนับจากวันนี้
      expirationDate: DateTime.now().add(const Duration(days: 30)), 
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _deptController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _deptController.dispose();
    super.dispose();
  }

  // ฟังก์ชันคำนวณวันคงเหลือและสถานะ
  Map<String, dynamic> _calculateStatus(StudentCardModel card) {
    final now = DateTime.now();
    Duration remainingTime = card.expirationDate.difference(now);
    bool isExpired = remainingTime.isNegative;
    String alertMessage;

    if (isExpired) {
      alertMessage = '⚠️ บัตรหมดอายุแล้ว!';
    } else if (remainingTime.inDays <= 30) {
      alertMessage = '🚨 ใกล้หมดอายุ: เหลือ ${remainingTime.inDays} วัน! โปรดต่ออายุ.';
    } else if (remainingTime.inDays <= 90) {
      alertMessage = '🟠 แจ้งเตือน: เหลือ ${remainingTime.inDays} วัน.';
    } else {
      alertMessage = '✅ ใช้งานได้: เหลือ ${remainingTime.inDays} วัน.';
    }

    return {
      'message': alertMessage,
      'isExpired': isExpired,
    };
  }

  // *** ฟีเจอร์ใหม่: ฟังก์ชันลบบัตร ***
  void _removeCard(int index) {
    final removedCard = _studentCards[index];
    setState(() {
      _studentCards.removeAt(index);
    });
    
    // แสดง SnackBar พร้อมปุ่ม Undo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('ลบบัตร ${removedCard.studentName} แล้ว'),
        action: SnackBarAction(
          label: 'เลิกทำ',
          onPressed: () {
            // คืนบัตรกลับเข้า List ณ ตำแหน่งเดิม
            setState(() {
              _studentCards.insert(index, removedCard);
            });
          },
        ),
      ),
    );
  }

  // Helper Widget สำหรับแสดงข้อมูลแต่ละแถว (คงเดิม)
  Widget _buildInfoRow(String label, String value, {bool isExpiration = false, bool isExpired = false}) {
    Color textColor = isExpiration && isExpired ? Colors.red : Colors.black87;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: textColor),
            ),
          ),
        ],
      ),
    );
  }

  // Widget สำหรับแสดงข้อมูลบัตรแต่ละใบ (ปรับปรุงให้ใช้ Dismissible)
  Widget _buildStudentCardItem(StudentCardModel card, int index) {
    final status = _calculateStatus(card);
    bool isExpired = status['isExpired'];
    String alertMessage = status['message'];

    // *** ใช้ Dismissible เพื่อเพิ่มฟีเจอร์ Swipe to Delete ***
    return Dismissible(
      // กำหนด Key ที่ไม่ซ้ำกันสำหรับ Dismissible (สำคัญมาก!)
      key: Key(card.studentId),
      direction: DismissDirection.endToStart, // อนุญาตให้ปัดจากขวาไปซ้ายเท่านั้น
      
      // ฉากหลังเมื่อปัดรายการ
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      
      // ฟังก์ชันที่ถูกเรียกเมื่อปัดรายการเสร็จสิ้น
      onDismissed: (direction) {
        _removeCard(index);
      },

      child: Card(
        elevation: 4,
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'บัตรนักศึกษา: ${card.studentName}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isExpired ? Colors.red.shade800 : Colors.deepPurple,
                ),
              ),
              const Divider(),
              _buildInfoRow('รหัส:', card.studentId),
              _buildInfoRow('สาขา:', card.department),
              _buildInfoRow(
                'วันหมดอายุ:',
                '${card.expirationDate.day.toString().padLeft(2, '0')}/${card.expirationDate.month.toString().padLeft(2, '0')}/${card.expirationDate.year}',
                isExpiration: true,
                isExpired: isExpired,
              ),
              const SizedBox(height: 8),
              // แสดงสถานะการแจ้งเตือน
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isExpired ? Colors.red.shade100 : Colors.deepPurple.shade50,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    alertMessage,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isExpired ? Colors.red.shade900 : Colors.deepPurple.shade700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // ฟังก์ชันแสดง Form สำหรับเพิ่มบัตร (เหมือนเดิม)
  void _showAddCardForm() {
    _idController.clear();
    _nameController.clear();
    _deptController.clear();
    _selectedDate = null;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('เพิ่มบัตรนักศึกษาใหม่', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Divider(),
                  _buildTextField(_idController, 'รหัสนักศึกษา', Icons.badge),
                  _buildTextField(_nameController, 'ชื่อ-นามสกุล', Icons.person),
                  _buildTextField(_deptController, 'สาขาวิชา', Icons.school),
                  const SizedBox(height: 10),
                  
                  StatefulBuilder(
                    builder: (BuildContext context, StateSetter setModalState) {
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedDate == null 
                              ? 'วันหมดอายุ: ยังไม่ได้เลือก' 
                              : 'วันหมดอายุ: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today),
                            label: const Text('เลือกวันที่'),
                            onPressed: () => _selectDate(setModalState),
                          ),
                        ],
                      );
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveNewCard,
                      child: const Text('บันทึกบัตร'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Helper Widget สำหรับ Text Field ใน Form (เหมือนเดิม)
  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'กรุณากรอกข้อมูล $label';
          }
          return null;
        },
      ),
    );
  }

  // ฟังก์ชันเลือกวันที่จากปฏิทิน (เหมือนเดิม)
  Future<void> _selectDate(StateSetter setModalState) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setModalState(() {
        _selectedDate = picked;
      });
    }
  }

  // ฟังก์ชันบันทึกข้อมูลบัตรใหม่ (เหมือนเดิม)
  void _saveNewCard() {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      final newCard = StudentCardModel(
        studentId: _idController.text,
        studentName: _nameController.text,
        department: _deptController.text,
        expirationDate: _selectedDate!,
      );

      setState(() {
        _studentCards.add(newCard);
      });

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เพิ่มบัตร ${newCard.studentName} เรียบร้อยแล้ว')),
      );
    } else if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเลือกวันหมดอายุด้วย')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('แจ้งเตือนวันหมดอายุบัตรนักศึกษา'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCardForm,
        label: const Text('เพิ่มบัตร'),
        icon: const Icon(Icons.add),
      ),
      
      body: _studentCards.isEmpty
          ? const Center(
              child: Text(
                'ยังไม่มีบัตรนักศึกษา\nกรุณากดปุ่ม + เพื่อเพิ่มบัตร',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _studentCards.length,
              itemBuilder: (context, index) {
                final card = _studentCards[index];
                // *** ใช้ Widget ที่สร้างขึ้นใหม่ พร้อมฟีเจอร์ Dismissible ***
                return _buildStudentCardItem(card, index);
              },
            ),
    );
  }
}