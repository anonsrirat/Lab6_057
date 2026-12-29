import 'package:lab6_057/Form_Screen.dart';
import 'package:material_ui/material_ui.dart';

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<MainScreen> {
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("ระบบลงทะเบียนกิจกรรม")),
      body: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 250,
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FormScreen(),
                      ),
                    );
                  },
                  child: Text('เพิ่มข้อมูล'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
