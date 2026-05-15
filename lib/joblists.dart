import 'package:flutter/material.dart';
import 'package:project3/colors.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'home.dart';

import 'package:project3/home.dart';

// fields that JobLists requires (onSearch to update the UI to the homescreen and screenWidth for bigger screens)
class JoblistsPage extends StatefulWidget {
   final Future<void> Function(String) onSearch;
   final double screenWidth;
  const JoblistsPage({required this.onSearch, required this.screenWidth});
  
  

  @override
  State<JoblistsPage> createState() => _JoblistsPageState();
}

// Create a List of key-value pairs for our different industries
class _JoblistsPageState extends State<JoblistsPage> {
  List<Map<String, String>> industryJobs = [
    {"id": "admin", "industry": "Admin & Virtual Assistant"},
    {"id": "business", "industry": "Business Development"},
    {"id": "content", "industry": "Content & Editorial"},
    {"id": "design", "industry": "Creative & Design"},
    {"id": "customer", "industry": "Customer Success"},
    {"id": "data", "industry": "Data Science & Analytics"},
    {"id": "admin", "industry": "DevOps & Infrastructure"},
    {"id": "education", "industry": "Education & E-learning"},
    {"id": "healthcare", "industry": "Healthcare & Medical"},
    {"id": "hr", "industry": "HR & Recruiting"},
    {"id": "marketing", "industry": "Marketing & Sales"},
    {"id": "management", "industry": "Product & Operations"},
    {"id": "dev", "industry": "Programming"},
    {"id": "seller", "industry": "Sales"},
    {"id": "seo", "industry": "SEO"},
    {"id": "social", "industry": "Social Media Marketing"},
    {"id": "engineering", "industry": "Software Engineering"},
    {"id": "tech", "industry": "Technical Support"},
    {"id": "web", "industry": "Web & App Design"},
    

  ];
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.scaffoldBackground,
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: widget.screenWidth < 600 ? 2 : 3, // Two columns for bigger screens, else 3
          mainAxisSpacing: 16,
          crossAxisSpacing: 14,
          childAspectRatio: 1.5,
        ),
        padding: EdgeInsets.all(24),
        itemCount: industryJobs.length,
        itemBuilder: (context, index) {
          final category = industryJobs[index];
          return Material(
            color: AppColors.mainBackground,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: () async => {
              // wait for data to be found to display jobs based on id
                await widget.onSearch(category['id']!)
              },
              splashColor: AppColors.typicalWhite.withAlpha(70),
              borderRadius: BorderRadius.circular(8),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(3.0),
                  child: Text(
                    "${category["industry"]}",
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                    
                  ),
                ),
              ),
            ),
          );
        },
      )
     );
  }
}