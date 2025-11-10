import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const UpdateBookApp());
}

class UpdateBookApp extends StatelessWidget {
  const UpdateBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Update Book Copies',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const UpdateBookHomePage(),
    );
  }
}

class UpdateBookHomePage extends StatefulWidget {
  const UpdateBookHomePage({super.key});

  @override
  State<UpdateBookHomePage> createState() => _UpdateBookHomePageState();
}

class _UpdateBookHomePageState extends State<UpdateBookHomePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _copiesController = TextEditingController();

  final CollectionReference _books =
      FirebaseFirestore.instance.collection('books');

  Map<String, dynamic>? _bookData;
  String _docId = '';
  String _statusMessage = '';

  /// Search for book by title
  Future<void> _searchBook() async {
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      setState(() {
        _statusMessage = 'Please enter a book title';
        _bookData = null;
      });
      return;
    }

    try {
      final querySnapshot =
          await _books.where('title', isEqualTo: title).get();

      if (querySnapshot.docs.isEmpty) {
        setState(() {
          _statusMessage = 'Book not found';
          _bookData = null;
          _docId = '';
        });
      } else {
        final doc = querySnapshot.docs.first;
        setState(() {
          _bookData = doc.data() as Map<String, dynamic>;
          _docId = doc.id;
          _copiesController.text = _bookData!['copies'].toString();
          _statusMessage = '';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error fetching book details';
        _bookData = null;
        _docId = '';
      });
    }
  }

  /// Update the copies count in Firestore
  Future<void> _updateCopies() async {
    if (_docId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please search for a book first')),
      );
      return;
    }

    final copiesText = _copiesController.text.trim();
    final copies = int.tryParse(copiesText);

    if (copies == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid number of copies')),
      );
      return;
    }

    try {
      await _books.doc(_docId).update({'copies': copies});
      final updatedDoc = await _books.doc(_docId).get();

      setState(() {
        _bookData = updatedDoc.data() as Map<String, dynamic>;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Book copies updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update book copies')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Book Copies'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Enter Book Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _searchBook,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              child: const Text(
                'Search',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            // Display book details if found
            if (_statusMessage.isNotEmpty)
              Text(
                _statusMessage,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

            if (_bookData != null) ...[
              Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Title: ${_bookData!['title']}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text('Author: ${_bookData!['author']}'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _copiesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Update Number of Copies',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _updateCopies,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 12),
                        ),
                        child: const Text(
                          'Update',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
