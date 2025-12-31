import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:labcour/home_screen.dart';
import 'package:lottie/lottie.dart';

class UpdateScreen extends StatefulWidget {
  final String? bookname;
  final String? authorName;
  final String? price;
  final String? edition;
  final String? docid;

  const UpdateScreen({
    required this.bookname,
    required this.authorName,
    required this.price,
    required this.edition,
    required this.docid,
    super.key,
  });

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  final TextEditingController bookNameController = TextEditingController();
  final TextEditingController authorNameController = TextEditingController();
  final TextEditingController bookPriceController = TextEditingController();
  final TextEditingController bookEditionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    bookNameController.text = widget.bookname ?? '';
    authorNameController.text = widget.authorName ?? '';
    bookPriceController.text = widget.price ?? '';
    bookEditionController.text = widget.edition ?? '';
  }

  @override
  void dispose() {
    bookNameController.dispose();
    authorNameController.dispose();
    bookPriceController.dispose();
    bookEditionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.only(
          left: 35.0,
          right: 35.0,
          top: 50.0,
          bottom: 8.0,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ✅ Corrected Lottie asset path and filename (must be .json)
              Lottie.asset('assets/lottie_books.json',
                  height: 200),

              const SizedBox(height: 50),
              TextField(
                controller: bookNameController,
                decoration: const InputDecoration(
                  labelText: 'Book Name',
                  hintText: 'Enter the name of the book',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: authorNameController,
                decoration: const InputDecoration(
                  labelText: 'Author Name',
                  hintText: 'Enter the name of the author',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bookPriceController,
                decoration: const InputDecoration(
                  labelText: 'Book Price',
                  hintText: 'Enter the price of the book',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bookEditionController,
                decoration: const InputDecoration(
                  labelText: 'Book Edition',
                  hintText: 'Enter the edition of the book',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 40),
              InkWell(
                onTap: () async {
                  await FirebaseFirestore.instance
                      .collection('Books')
                      .doc(widget.docid)
                      .update({
                    'Book Name': bookNameController.text.trim(),
                    'Author Name': authorNameController.text.trim(),
                    'Book Price': bookPriceController.text.trim(),
                    'Book Edition': bookEditionController.text.trim(),
                  });

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Updated successfully')),
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                    );
                  }
                },
                child: Container(
                  height: 60,
                  width: 280,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 243, 123, 135),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      'Update Data',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
