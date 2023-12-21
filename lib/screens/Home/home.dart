import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noteapps_ahmaddev02/screens/editor/note_editor.dart';
import 'package:noteapps_ahmaddev02/screens/reader/notes_reader.dart';

import 'package:noteapps_ahmaddev02/widgets/note_card.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> deleteNote(DocumentSnapshot doc) async {
    await FirebaseFirestore.instance.collection('Notes').doc(doc.id).delete();
  }

  bool shimmerEnabled = true;
  String searchKey = "";

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          shimmerEnabled = false;
        });
      }
    });
  }

  Future<void> refreshData() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 8.0,
        title: const Text(
          " SHARING NOTES AHMADDEV02",
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 14, left: 8.0, right: 8.0),
        child: shimmerEnabled
            ? Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 1,
                            blurRadius: 4,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: TextField(
                        onChanged: (value) {},
                        decoration: InputDecoration(
                          hintText: "Search your note...",
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const Text(
                      "Catatan Anda",
                    ),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection("Notes")
                            .snapshots(),
                        builder:
                            (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasData) {
                            return GridView(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2),
                              children: snapshot.data!.docs.map((note) {
                                return noteCard(() {}, note);
                              }).toList(),
                            );
                          }
                          return const Text(
                            "Tidak ada Notes",
                          );
                        },
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.5),
                          spreadRadius: 1,
                          blurRadius: 4,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          searchKey = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Search your note...",
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Text(
                    "Notes Sharing",
                    style: GoogleFonts.roboto(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Expanded(
                    child: FutureBuilder<ConnectivityResult>(
                      future: Connectivity().checkConnectivity(),
                      builder: (BuildContext context,
                          AsyncSnapshot<ConnectivityResult> snapshot) {
                        if (snapshot.hasData) {
                          if (snapshot.data != ConnectivityResult.none) {
                            return RefreshIndicator(
                              onRefresh: refreshData,
                              child: StreamBuilder<QuerySnapshot>(
                                stream: searchKey.isEmpty
                                    ? FirebaseFirestore.instance
                                        .collection("Notes")
                                        .snapshots()
                                    : FirebaseFirestore.instance
                                        .collection("Notes")
                                        .orderBy('note_title')
                                        .startAt([searchKey]).endAt(
                                            ['$searchKey\uf8ff']).snapshots(),
                                builder: (context,
                                    AsyncSnapshot<QuerySnapshot> snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }
                                  if (snapshot.hasData &&
                                      snapshot.data!.docs.isNotEmpty) {
                                    return GridView(
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2),
                                      children: snapshot.data!.docs.map(
                                        (note) {
                                          return GestureDetector(
                                            onLongPress: () async {
                                              final result =
                                                  await showDialog<bool>(
                                                context: context,
                                                builder: (context) =>
                                                    AlertDialog(
                                                  title:
                                                      const Text('Delete Note'),
                                                  content: const Text(
                                                      'Apakah kamu yakin ingin mengahapus note ini?'),
                                                  actions: <Widget>[
                                                    TextButton(
                                                      child:
                                                          const Text('Cancel'),
                                                      onPressed: () {
                                                        Navigator.of(context)
                                                            .pop(false);
                                                      },
                                                    ),
                                                    TextButton(
                                                      child: const Text('OK'),
                                                      onPressed: () {
                                                        Navigator.of(context)
                                                            .pop(true);
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              );
                                              if (result != null && result) {
                                                deleteNote(note);
                                              }
                                            },
                                            child: noteCard(() {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      NoteReaderScreen(
                                                          doc: note),
                                                ),
                                              );
                                            }, note),
                                          );
                                        },
                                      ).toList(),
                                    );
                                  } else {
                                    return RefreshIndicator(
                                      onRefresh: refreshData,
                                      child: ListView(
                                        children: [
                                          Center(
                                            child: Text(
                                              "Tidak ada Notes",
                                              style: GoogleFonts.nunito(
                                                color: Colors.black,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                },
                              ),
                            );
                          } else {
                            return RefreshIndicator(
                              onRefresh: refreshData,
                              child: ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: const [
                                  Padding(
                                    padding: EdgeInsets.only(top: 300),
                                    child: Center(
                                      child: Text(
                                        'Internet Anda terputus, silakan periksa koneksi Anda.',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        } else {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NoteEditorScreen(),
            ),
          );
        },
        label: const Text('Add Notes'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
