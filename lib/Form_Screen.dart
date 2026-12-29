import 'package:material_ui/material_ui.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // 1. TextEditingController อย่างน้อย 2 ฟิลด์ (ในที่นี้ทำครบทุกช่องเพื่อให้ล้างข้อมูลง่าย)
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _activityNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  // ตัวเลือกสำหรับ Dropdown
  final List<String> _activityTypes = [
    'วิชาการ',
    'กีฬาและนันทนาการ',
    'บำเพ็ญประโยชน์',
    'ศิลปวัฒนธรรม',
  ];
  String? _selectedType;

  // ตัวเลือกสำหรับ RadioListTile
  String _participationMode = 'Onsite';

  // ตัวเลือกสำหรับ CheckboxListTile
  final Map<String, bool> _skills = {
    'การทำงานเป็นทีม': false,
    'การสื่อสาร': false,
    'ภาวะผู้นำ': false,
    'การแก้ปัญหา': false,
  };

  // ตัวเลือกสำหรับ SwitchListTile
  bool _isUrgent = false;

  // ตัวแปรเก็บวันที่ที่เลือก
  DateTime? _selectedDate;

  // 2. คืนทรัพยากร Controller เมื่อออกจากหน้าจอ
  @override
  void dispose() {
    _studentIdController.dispose();
    _activityNameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _emailController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  // ฟังก์ชันเปิด Date Picker (ห้ามเลือกวันที่ย้อนหลัง)
  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today, // ห้ามเลือกย้อนหลัง
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  // ฟังก์ชันบันทึกข้อมูล
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final selectedSkills = _skills.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      // แสดงข้อมูลบน Console
      debugPrint('========== ข้อมูลลงทะเบียนกิจกรรม ==========');
      debugPrint('รหัสนิสิต: ${_studentIdController.text.trim()}');
      debugPrint('ชื่อกิจกรรม: ${_activityNameController.text.trim()}');
      debugPrint('รายละเอียด: ${_descriptionController.text.trim()}');
      debugPrint('สถานที่จัดกิจกรรม: ${_locationController.text.trim()}');
      debugPrint('อีเมลผู้สมัคร: ${_emailController.text.trim()}');
      debugPrint('ประเภทกิจกรรม: $_selectedType');
      debugPrint('รูปแบบการเข้าร่วม: $_participationMode');
      debugPrint(
        'ทักษะที่ได้รับ: ${selectedSkills.isEmpty ? "ไม่ได้ระบุ" : selectedSkills.join(", ")}',
      );
      debugPrint('กิจกรรมเร่งด่วน: ${_isUrgent ? "ใช่" : "ไม่ใช่"}');
      debugPrint('วันที่จัดกิจกรรม: ${_dateController.text}');
      debugPrint('===========================================');

      // แสดง SnackBar แจ้งเตือน
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('บันทึกข้อมูลกิจกรรมสำเร็จ'),
          backgroundColor: Colors.green,
          elevation: 10,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(12),
        ),
      );
    }
  }

  // ฟังก์ชันล้างข้อมูลทั้งหมด
  void _resetForm() {
    _formKey.currentState!.reset();

    _studentIdController.clear();
    _activityNameController.clear();
    _descriptionController.clear();
    _locationController.clear();
    _emailController.clear();
    _dateController.clear();

    setState(() {
      _selectedType = null;
      _participationMode = 'Onsite';
      _skills.updateAll((key, value) => false);
      _isUrgent = false;
      _selectedDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('แบบฟอร์มลงทะเบียนกิจกรรม'),
        centerTitle: true,
      ),
      // 3. ใช้ SingleChildScrollView ป้องกัน Keyboard Overflow
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- ข้อมูลพื้นฐาน ---
                const Text(
                  'ข้อมูลพื้นฐาน',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _studentIdController,
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person),
                    labelText: 'รหัสนิสิต',
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length != 10) {
                      return 'กรุณาระบุรหัสนิสิตให้ครบ 10 หลัก';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _activityNameController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.event),
                    labelText: 'ชื่อกิจกรรม',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'โปรดระบุชื่อกิจกรรม';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.description),
                    labelText: 'รายละเอียดกิจกรรม',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'โปรดระบุรายละเอียดกิจกรรม';
                    }
                    if (value.trim().length < 10) {
                      return 'รายละเอียดกิจกรรมต้องมีความยาวไม่น้อยกว่า 10 ตัวอักษร';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.location_on),
                    labelText: 'สถานที่จัดกิจกรรม',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'โปรดระบุสถานที่จัดกิจกรรม';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.email),
                    labelText: 'อีเมลผู้สมัคร',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'โปรดระบุอีเมลผู้สมัคร';
                    }
                    final emailRegex = RegExp(
                      r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$',
                    );
                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'รูปแบบอีเมลไม่ถูกต้อง';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // --- Selection Widgets ---
                const Text(
                  'รายละเอียดเพิ่มเติม',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // DropdownButtonFormField: ประเภทกิจกรรม
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category),
                    labelText: 'ประเภทกิจกรรม',
                    border: OutlineInputBorder(),
                  ),
                  items: _activityTypes.map((type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'โปรดเลือกประเภทกิจกรรม';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // Date Picker: วันที่จัดกิจกรรม (readOnly)
                TextFormField(
                  controller: _dateController,
                  readOnly: true,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.calendar_today),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                    labelText: 'วันที่จัดกิจกรรม',
                    hintText: 'แตะเพื่อเลือกวันที่',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'โปรดเลือกวันที่จัดกิจกรรม';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // RadioListTile: รูปแบบการเข้าร่วม
                const Text(
                  'รูปแบบการเข้าร่วม',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                RadioGroup<String>(
                  groupValue: _participationMode,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _participationMode = value;
                      });
                    }
                  },
                  child: const Column(
                    children: [
                      RadioListTile<String>(
                        value: 'Onsite',
                        title: Text('Onsite (เข้าร่วม ณ สถานที่จัดงาน)'),
                      ),
                      RadioListTile<String>(
                        value: 'Online',
                        title: Text('Online (เข้าร่วมออนไลน์)'),
                      ),
                    ],
                  ),
                ),
                const Divider(),

                // CheckboxListTile: ทักษะที่ได้รับ
                const Text(
                  'ทักษะที่ได้รับ',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                ..._skills.keys.map((skill) {
                  return CheckboxListTile(
                    title: Text(skill),
                    value: _skills[skill],
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (bool? checked) {
                      setState(() {
                        _skills[skill] = checked ?? false;
                      });
                    },
                  );
                }),
                const Divider(),

                // SwitchListTile: สถานะกิจกรรมเร่งด่วน
                SwitchListTile(
                  title: const Text('สถานะกิจกรรมเร่งด่วน'),
                  subtitle: const Text('เปิดใช้งานหากต้องการดำเนินการเร่งด่วน'),
                  secondary: Icon(
                    Icons.priority_high,
                    color: _isUrgent ? Colors.red : Colors.grey,
                  ),
                  contentPadding: EdgeInsets.zero,
                  value: _isUrgent,
                  onChanged: (bool value) {
                    setState(() {
                      _isUrgent = value;
                    });
                  },
                ),
                const SizedBox(height: 24),

                // --- ปุ่มคำสั่ง ---
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _submitForm,
                        icon: const Icon(Icons.save),
                        label: const Text('บันทึกข้อมูล'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _resetForm,
                        icon: const Icon(Icons.refresh),
                        label: const Text('ล้างข้อมูล'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}