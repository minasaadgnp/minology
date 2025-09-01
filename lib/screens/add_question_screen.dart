// lib/screens/add_question_screen.dart

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
  int? _correctAnswerIndex;
  bool _isLoading = false;

  // Store the picked file object itself
  XFile? _pickedImage;
  final picker = ImagePicker();

  // !! IMPORTANT: Replace with your Cloudinary credentials
  final cloudinary = CloudinaryPublic('YOUR_CLOUD_NAME', 'YOUR_UPLOAD_PRESET', cache: false);

  // Function to pick an image from the gallery
  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = pickedFile;
      });
    }
  }

  Future<void> _saveQuestion() async {
    if (_formKey.currentState!.validate()) {
      if (_correctAnswerIndex == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء تحديد الإجابة الصحيحة')));
        return;
      }
      setState(() => _isLoading = true);
      String? imageUrl;

      try {
        // 1. Upload image to Cloudinary if one is selected
        if (_pickedImage != null) {
          CloudinaryResponse response = await cloudinary.uploadFile(
            // **THE FIX IS HERE**: Use fromFile with the picked image's path
            CloudinaryFile.fromFile(_pickedImage!.path, resourceType: CloudinaryResourceType.Image),
          );
          imageUrl = response.secureUrl;
        }

        // 2. Save question to Firestore with the image URL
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
          'imageUrl': imageUrl,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إضافة السؤال بنجاح')));
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ: ${e.toString()}')));
        }
      } finally {
        if(mounted){
          setState(() => _isLoading = false);
        }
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

                  // Image section
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _pickedImage == null
                        ? Center(child: TextButton.icon(icon: const Icon(Icons.image), label: const Text("إضافة صورة (اختياري)"), onPressed: _pickImage))
                        // **THE FIX IS HERE**: Displaying the image based on platform
                        : kIsWeb 
                            ? Image.network(_pickedImage!.path, fit: BoxFit.cover) 
                            : Image.file(File(_pickedImage!.path), fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 20),

                  const Text('الاختيارات:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                      onChanged: (value) => setState(() => _correctAnswerIndex = value),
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