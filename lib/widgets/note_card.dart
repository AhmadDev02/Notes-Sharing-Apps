import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:noteapps_ahmaddev02/style/app_thema.dart';

Widget noteCard(Function()? onTap, QueryDocumentSnapshot doc) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: AppThema.cardColor[doc['color_id']],
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3), // Warna shadow
            spreadRadius: 1, // Seberapa lebar shadow akan menyebar
            blurRadius: 5, // Seberapa buram shadow
            offset: const Offset(0, 4), // Posisi shadow
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            doc['note_title'],
            style: AppThema.mainTitle,
          ),
          const SizedBox(
            height: 4.0,
          ),
          Text(
            doc['creation_date'],
            style: AppThema.dateTitle,
          ),
          const SizedBox(
            height: 8.0,
          ),
          Text(
            doc['note_content'],
            style: AppThema.mainContent,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ],
      ),
    ),
  );
}
