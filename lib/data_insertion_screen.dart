import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
// Ensure this path matches your project structure
import 'package:labcour/home_screen.dart';
import 'package:lottie/lottie.dart';

class Datainsertionscreen extends StatefulWidget {
  const Datainsertionscreen({super.key});

  @override
  State<Datainsertionscreen> createState() => _DatainsertionscreenState();
}

class _DatainsertionscreenState extends State<Datainsertionscreen> {
  final TextEditingController bookNameController = TextEditingController();
  final TextEditingController authorNameController = TextEditingController();
  final TextEditingController bookPriceController = TextEditingController();
  final TextEditingController bookEditionController = TextEditingController();

  String imageUrl = '';
  bool isUploading = false; // To show a loader during upload

  Future<void> uploadImage() async {
    ImagePicker imagePicker = ImagePicker();
    XFile? file = await imagePicker.pickImage(source: ImageSource.gallery);

    if (file == null) return;

    setState(() {
      isUploading = true;
    });

    // Use a proper file extension (e.g., .jpg)
    String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      // 1. Get the storage instance
      FirebaseStorage storage = FirebaseStorage.instance;

      // 2. Create the reference including the filename extension
      Reference ref = storage.ref().child('book_images').child(fileName);

      // 3. Upload the file
      // Note: Using putFile requires 'dart:io' File object
      UploadTask uploadTask = ref.putFile(File(file.path));

      // 4. Wait for completion and get URL
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      setState(() {
        imageUrl = downloadUrl;
        isUploading = false;
      });
      print("Upload Successful! URL: $imageUrl");

    } catch (e) {
      setState(() { isUploading = false; });
      print("Detailed Error: $e"); // This will show the real reason in the console
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Add New Book"), backgroundColor: Colors.white, elevation: 0,),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 35.0, vertical: 20.0),
          child: Column(
            children: [
              Lottie.asset(
                'assets/lottie_books.json',
                height: 180,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.book, size: 100),
              ),
              const SizedBox(height: 30),

              // Image Picker UI
              InkWell(
                onTap: isUploading ? null : uploadImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.pink.shade200),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: isUploading
                        ? const CircularProgressIndicator(color: Colors.pink)
                        : imageUrl.isEmpty
                        ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo, color: Colors.pink, size: 40),
                        Text("Upload Book Cover", style: TextStyle(color: Colors.pink)),
                      ],
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.network(imageUrl, fit: BoxFit.cover, width: double.infinity),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              customTextField(bookNameController, 'Book Name', Icons.book),
              const SizedBox(height: 10),
              customTextField(authorNameController, 'Author Name', Icons.person),
              const SizedBox(height: 10),
              customTextField(bookPriceController, 'Book Price', Icons.attach_money, keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              customTextField(bookEditionController, 'Book Edition', Icons.numbers),

              const SizedBox(height: 40),

              // Submit Button
              InkWell(
                onTap: () async {
                  if (bookNameController.text.isEmpty ||
                      authorNameController.text.isEmpty ||
                      bookPriceController.text.isEmpty ||
                      bookEditionController.text.isEmpty ||
                      imageUrl.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all fields and upload an image')),
                    );
                    return;
                  }

                  // Show Loading Overlay or Dialog if preferred
                  try {
                    await FirebaseFirestore.instance.collection('Books').add({
                      'Book Name': bookNameController.text.trim(),
                      'Author Name': authorNameController.text.trim(),
                      'Book Price': bookPriceController.text.trim(),
                      'Book Edition': bookEditionController.text.trim(),
                      'Image': imageUrl, // Now correctly saving the URL
                      'Added At': FieldValue.serverTimestamp(),
                    });

                    if (!mounted) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen()),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Book Added Successfully!'), backgroundColor: Colors.green),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                },
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 243, 123, 135),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      'Insert Data',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for TextFields
  Widget customTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.pink.shade300),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.pink, width: 2),
        ),
      ),
    );
  }
}