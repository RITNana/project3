import 'package:flutter/material.dart';
import 'joblists.dart';
import 'saved.dart';
import 'home.dart';
import 'colors.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/**
 * Bottom Nav Serves as the Main API Data-Handling and Tab Switching Algorithm
 */

// Custom Job Class that utilzies several constructors based on the Jobicy API properties
// companyName - Name of Company
// jobTitle - Title of Job
// jobLevel - Level of Job (Full-Time, Part-Time, any)
// jobDescription - Small exercpt of the job
// company Logo - Image of the Job's Logo

class Job {
  final String companyName;
  final String jobTitle;
  final String jobLevel;
  final String jobType;
  final String jobDescription;
  final String companyLogo;
  double progress; // used for Slider values

  Job({
    required this.companyLogo,
    required this.jobTitle,
    required this.jobLevel,
    required this.jobType,
    required this.jobDescription,
    required this.companyName,
    this.progress = 0.0, // set the value to 0.0
  });
}

class NavigationPage extends StatefulWidget {
  const NavigationPage({super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  bool isLoading = false; // default stage of data loading (nothing found)
  int currentBottomTab = 0; // set tab view to home tab
  final TextEditingController searchController = TextEditingController();
  List<Job> savedJobs = [];
  List<Job> foundJobs = [];

  // Send a response to the server
  // Check to see if the data is in the server (status code 200)
  // retrieve the response body and returns it as json
  //  for each job in the data, set the class constructor variables to the values found in the JSON's properties
  // setState - updates and showcases the update on the UI
  // If no results are found, showcase a scaffold message on this
  // IF there is an error, display the error message in the console
  Future<void> searchJobs(String query) async {
    setState(() {
      isLoading = true; // looking to retrieve data
    });

    String jobicyUrl = "https://jobicy.com/api/v2/remote-jobs?tag=$query"; // API Url
    var response = await http.get(Uri.parse(jobicyUrl));

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      var data = jsonResponse['jobs'];

      setState(() {
        foundJobs.clear();
        for (var job in data) {
          foundJobs.add(
            Job(
              companyName: job['companyName'] ?? 'Not Specified',
              jobTitle: job['jobTitle'] ?? 'Not Specified',
              jobType:
                  (job['jobType'] as List<dynamic>?)?.join(', ') ??
                  "Not Specified",
              jobLevel: job['jobLevel'] ?? 'Not Specified',
              jobDescription: job['jobExcerpt'] ?? 'Not Specified',
              companyLogo: job['companyLogo'] ?? 'Not Specified',
            ),
          );
        }
        isLoading = false; // once data has been laoded, set isLoading back to false
        if (foundJobs.isEmpty) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('No Jobs Found')));
        }
      });
    } else {
      print("ERROR: ${response.statusCode}");
    }
  }

  // Pass in a job object
  // Check to see if the jobTitle and companyName from a saved job and found job are the same
  // if the jobs has already been saved, remove it (make sure jobtitle, companyName, and logo match)
  void saveJob(Job job) {
    // setState(() {
    //   if (savedJobs.contains(job)) {
    //     savedJobs.remove(job);
    //   } else {
    //     savedJobs.add({
    //       "Company": job['Company Name'],
    //       "Job Title": job['Job Title'],
    //       "Job Type":  (job['Job Type'] as List<dynamic>?)?.join(', ')
    //     });
    //   }
    // });
    setState(() {
      final alreadySaved = savedJobs.any(
        (saved) =>
            saved.jobTitle == job.jobTitle &&
            saved.companyName == job.companyName,
      );

      if (alreadySaved) {
        savedJobs.removeWhere(
          (saved) =>
              saved.jobTitle == job.jobTitle &&
              saved.companyName == job.companyName &&
              saved.companyLogo == job.companyLogo,
        );
      } else {
        savedJobs.add(job);
      }
    });
  }

  // Update the UI for the progress bar value for each job
  void updateProgress(Job job, double progress) {
    setState(() {
      job.progress = progress;
    });
  }

// Prevent memory leaks from our searchController
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    searchController.dispose();
  }

// IndexStack - Prevents data from being last when switching to different tabs 
// Holds all our different views (HomeScreen, JobLists, SavedJobs)
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text("Jobify", textAlign: TextAlign.center),
        backgroundColor: AppColors.mainBackground,
      ),
      body: IndexedStack(
        index: currentBottomTab,
        children: [
          // HomeScreen View and its properties
          HomeScreen(
            foundJobs: foundJobs,
            searchController: searchController,
            onSearch: searchJobs,
            onClear: () => setState(() => foundJobs.clear()),
            savedJobs: savedJobs,
            onSaved: saveJob,
            isLoading: isLoading,
            screenWidth: width,
          ),
          JoblistsPage(
            // JobList (Industry) View and its properties
            onSearch: (id) async {
              await searchJobs(id);
              setState(() { 
                currentBottomTab = 0;
              });
            },
            screenWidth: width,
          ),
          SavedJobsPage(
            // SavedJobs View and its properties
            savedJobs: savedJobs,
            OnUpdateProgress: updateProgress,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.shifting,
        currentIndex: currentBottomTab,
        items: [
          BottomNavigationBarItem(
            backgroundColor: AppColors.cardBackground,
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            backgroundColor: AppColors.cardBackground,
            icon: Icon(Icons.category),
            label: "Industries",
          ),
          BottomNavigationBarItem(
            backgroundColor: AppColors.cardBackground,
            icon: Icon(Icons.list),
            label: "Saved Jobs",
          ),
        ],
        onTap: (value) {
          setState(() {
            currentBottomTab = value;
          });
        },
      ),
    );
  }
}
