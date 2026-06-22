import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDKSzA3OXahkUPYkem5b3W9a7vULLYe0-A",
      authDomain: "ass4-1e715.firebaseapp.com",
      projectId: "ass4-1e715",
      storageBucket: "ass4-1e715.firebasestorage.app",
      messagingSenderId: "797060647758",
      appId: "1:797060647758:web:439082334f20f3563f2c1f",
    ),
  );

  runApp(const MyApp());
}

// إضافة كلاس الـ MyApp الأساسي لحل مشكلة الخط الأحمر
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Assignment',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(), // الشاشة الرئيسية التي سنبني فيها الواجهة
    );
  }
}

// شاشة واجهة المستخدم (تضم الفورم وقائمة عرض البيانات)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final CollectionReference _usersCollection =
      FirebaseFirestore.instance.collection('users');

  // دالة حفظ البيانات إلى Firebase
  void _saveData() async {
    if (_nameController.text.isNotEmpty && _emailController.text.isNotEmpty) {
      await _usersCollection.add({
        'name': _nameController.text,
        'email': _emailController.text,
      });
      _nameController.clear();
      _emailController.clear();

      // لمسة شخصية: رسالة نجاح الحفظ
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم حفظ البيانات بنجاح!')),
      );
    }
  }

  // دالة حذف البيانات من Firebase
  void _deleteData(String docId) async {
    await _usersCollection.doc(docId).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حذف العنصر بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بيانات المستخدمين')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // حقول إدخال البيانات (Form)
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'الاسم'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveData,
              child: const Text('حفظ البيانات'),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const Text('المستخدمين المحفوظين:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // استرجاع البيانات وعرضها تلقائياً باستخدام StreamBuilder
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _usersCollection.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final docId = docs[index].id;
                      return ListTile(
                        title: Text(data['name'] ?? ''),
                        subtitle: Text(data['email'] ?? ''),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteData(docId), // ميزة الحذف
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
