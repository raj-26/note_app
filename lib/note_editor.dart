import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NoteEditorScreen extends StatefulWidget {
  final Map<String, dynamic>? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final supabase = Supabase.instance.client;

  late TextEditingController _titleController;
  late TextEditingController _contentControllerl;
  String _selectedCategory = 'Personal';
  bool _saving = false;

  final List<String> _categories = [
    'Personal',
     'Work',
      'Ideas',
      'Shopping',
       'Other',
       ];

  @override
  initState() {
    // TODO: implement initState
    super.initState();
    _titleController = TextEditingController(text: widget.note?['title'] ?? '');

    _contentControllerl = TextEditingController(
      text: widget.note?['content'] ?? '',
    );

    _selectedCategory = widget.note?['category'] ?? 'Personal';
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _titleController.dispose();
    _contentControllerl.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_titleController.text.isEmpty) {
      final snackBar = SnackBar(content: Text('Title cannot be empty'));
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final data = {
        'title': _titleController.text,
        'content': _contentControllerl.text,

        'category': _selectedCategory,
        'user_id': supabase.auth.currentUser!.id,
      };

      if (widget.note == null) {
        await supabase.from('notes').insert(data);
      } else {
        await supabase.from('notes').update(data).eq('id', widget.note!['id']);
      }

      if (mounted) {
        Navigator.pop(context);
        final snackBar = SnackBar(content: Text('Notes Saved successfully'));
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }

    } catch (e) {
      if (mounted) {
        final snackBar = SnackBar(content: Text('Failed to save note: $e'));
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.note == null ? 'New Note' : 'Edit Note',
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          if(_saving)
          Center(
            child: Padding(
              padding:EdgeInsets.all(16),
              child: SizedBox(
                width:  20,
                height:  20,
                child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ),
          )
          else IconButton(
            onPressed: _saveNote,
            icon: Icon(Icons.check,
             color: Colors.black),
          ),
        ]
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              items: _categories
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
              decoration: InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _contentControllerl,
                decoration: InputDecoration(
                  labelText: 'Start typing your note.....',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                maxLines: null,
                expands: true,
                keyboardType: TextInputType.multiline,
              ),
            ),

          ],
          ),
      ),
    );
  }
}
