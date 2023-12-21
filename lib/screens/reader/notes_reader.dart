import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:noteapps_ahmaddev02/style/app_thema.dart';

class NoteReaderScreen extends StatefulWidget {
  final QueryDocumentSnapshot doc;

  const NoteReaderScreen({super.key, required this.doc});

  @override
  State<NoteReaderScreen> createState() => _NoteReaderScreenState();
}

class _NoteReaderScreenState extends State<NoteReaderScreen> {
  late TextEditingController titleController;
  late TextEditingController contentController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.doc['note_title']);
    contentController = TextEditingController(text: widget.doc['note_content']);
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  Future<void> updateNote() async {
    await FirebaseFirestore.instance
        .collection('Notes')
        .doc(widget.doc.id)
        .update({
      'note_title': titleController.text,
      'note_content': contentController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    int color_id = widget.doc['color_id'];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.doc['note_title'],
          style: AppThema.mainTitle,
        ),
        backgroundColor: AppThema.cardColor[color_id],
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () async {
                  final result = await showDialog<String>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Edit Title'),
                      content: TextField(
                        controller: titleController,
                        autofocus: true,
                      ),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Cancel'),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        TextButton(
                          child: const Text('OK'),
                          onPressed: () {
                            Navigator.of(context).pop(titleController.text);
                          },
                        ),
                      ],
                    ),
                  );
                  if (result != null) {
                    setState(() {
                      titleController.text = result;
                    });
                    updateNote();
                  }
                },
                child: Text(
                  titleController.text,
                  style: AppThema.mainTitle,
                ),
              ),
              const SizedBox(
                height: 4.0,
              ),
              Text(
                widget.doc['creation_date'],
                style: AppThema.dateTitle,
              ),
              const SizedBox(
                height: 20.0,
              ),
              GestureDetector(
                onTap: () async {
                  final result = await showDialog<String>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Edit Note Content'),
                      content: TextField(
                        controller: contentController,
                        autofocus: true,
                        maxLines: 10,
                      ),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Cancel'),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        TextButton(
                          child: const Text('OK'),
                          onPressed: () {
                            Navigator.of(context).pop(contentController.text);
                          },
                        ),
                      ],
                    ),
                  );
                  if (result != null) {
                    setState(() {
                      contentController.text = result;
                    });
                    updateNote();
                  }
                },
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    contentController.text,
                    style: AppThema.mainContent,
                    textAlign: TextAlign.justify,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
