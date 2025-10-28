import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_button.dart';
import '../constants/app_strings.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  int _rating = 5;
  final _commentCtrl = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Feedback"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              "Rate Your Experience",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return IconButton(
                  icon: Icon(
                    Icons.star,
                    size: 40,
                    color: i < _rating ? Colors.amber : Colors.grey[300],
                  ),
                  onPressed: () => setState(() => _rating = i + 1),
                );
              }),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _commentCtrl,
              decoration: InputDecoration(
                labelText: "Comment (optional)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 30),
            CustomButton(
              text: AppStrings.submit,
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    await FirebaseFirestore.instance.collection('feedback').add({
      'userId': FirebaseAuth.instance.currentUser!.uid,
      'rating': _rating,
      'comment': _commentCtrl.text,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (!mounted) return; // ← ADD THIS
    setState(() => _loading = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Thank you!")));
    Navigator.pop(context);
  }
}
