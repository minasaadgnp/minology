import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddQuestionScreen extends StatefulWidget {
  const AddQuestionScreen({super.key});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _option1Controller = TextEditingController();
  final _option2Controller = TextEditingController();
  final _option3Controller = TextEditingController();
  final _option4Controller = TextEditingController();
  final _explanationController = TextEditingController();
  int? _correctAnswerIndex; // لتخزين الإجابة الصحيحة
  bool _isLoading = false;

  Future<void> _saveQuestion() async {
    if (_formKey.currentState!.validate()) {
      if (_correctAnswerIndex == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرجاء تحديد الإجابة الصحيحة')),
        );
        return;
      }
      setState(() => _isLoading = true);

      try {
        await FirebaseFirestore.instance.collection('Questions').add({
          'questionText': _questionController.text.trim(),
          'options': [
            _option1Controller.text.trim(),
            _option2Controller.text.trim(),
            _option3Controller.text.trim(),
            _option4Controller.text.trim(),
          ],
          'correctAnswerIndex': _correctAnswerIndex,
          'explanation': _explanationController.text.trim(),
          'imageUrl': null, // سنضيف تحميل الصور لاحقًا
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم إضافة السؤال بنجاح')),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة سؤال جديد'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveQuestion,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  TextFormField(
                    controller: _questionController,
                    decoration: const InputDecoration(labelText: 'نص السؤال', border: OutlineInputBorder()),
                    validator: (value) => value!.isEmpty ? 'الرجاء إدخال نص السؤال' : null,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  const Text('الاختيارات:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  // بناء الاختيارات مع أزرار الراديو
                  ...List.generate(4, (index) {
                    final controllers = [_option1Controller, _option2Controller, _option3Controller, _option4Controller];
                    return RadioListTile<int>(
                      title: TextFormField(
                        controller: controllers[index],
                        decoration: InputDecoration(labelText: 'الاختيار ${index + 1}'),
                        validator: (value) => value!.isEmpty ? 'الرجاء ملء هذا الحقل' : null,
                      ),
                      value: index,
                      groupValue: _correctAnswerIndex,
                      onChanged: (value) {
                        setState(() {
                          _correctAnswerIndex = value;
                        });
                      },
                    );
                  }),
                  const SizedBox(height: 20),
                   TextFormField(
                    controller: _explanationController,
                    decoration: const InputDecoration(labelText: 'شرح الإجابة (اختياري)', border: OutlineInputBorder()),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
    );
  }
}