import 'package:flutter/material.dart';
import 'colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bottom_nav.dart';

/**
 * HomeScreen Widget handles the main View of what our UI looks like 
 * widget is used to refrenjce our Parent Widgets 
 * JobDetailsPage references the UI for each Job Inkwell that is selected 
 * JobSearch references our TextFormFiels and handling Input Validation
 */

// Declare fields pertaining to finding jobs, clearing the search field, saving jobs, etc
class HomeScreen extends StatefulWidget {
  final List<Job> foundJobs;
  final TextEditingController searchController;
  final Future<void> Function(String) onSearch;
  final VoidCallback onClear;
  final bool isLoading;
  final Function(Job) onSaved;
  final List<Job> savedJobs;
  final double screenWidth;

// declare the constructors which serve as REQUIRED parameters 
  const HomeScreen({
    required this.foundJobs,
    required this.searchController,
    required this.onSearch,
    required this.onClear,
    required this.onSaved,
    required this.savedJobs,
    required this.isLoading,
    required this.screenWidth
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<FormState> myForm_id = GlobalKey<FormState>(); // declared to save and validate form state
  late SharedPreferences myPrefs;

  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsGeometry.all(10),
            child: JobSearch(
              searchController: widget.searchController,
              formKey: myForm_id,
            ),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 25.0),
                child: ElevatedButton(
                  onPressed: () {
                    // Run when the form field has a value inside 
                    FocusManager.instance.primaryFocus?.unfocus();
                    if (myForm_id.currentState!.validate()) {
                      widget.onSearch(widget.searchController.text);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        // runs when invalid
                        SnackBar(
                          content: Text('Please fix issues and try again!'),
                          backgroundColor: Colors.grey[800],
                        ),
                      );
                    }
                    widget.foundJobs.clear(); // clear all old job results
                  },
                  child: Text("Search Jobs!"),
                  style: Theme.of(context).elevatedButtonTheme.style,
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 50.0),
                child: ElevatedButton(
                  onPressed: () {
                    // clear job results from our list of job instances + UI, clear value in search field
                    widget.foundJobs.clear();
                    widget.onClear();
                    widget.searchController.clear();
                  },
                  child: Text("Clear Results!"),
                  style: Theme.of(context).elevatedButtonTheme.style,
                ),
              ),
            ],
          ),

      // If the data is laoding, showcase indicator, else, display our gridview of all found job results
          Expanded(
            child: widget.isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: AppColors.mainBackground,
                          backgroundColor: AppColors.contentBackground,
                        ),
                        Text(
                          "Loading",
                          style: TextStyle(
                            color: AppColors.typicalWhite
                            ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      // if the size of our screen is more than 600 (mobile) showcase 4 results in each row, else 2
                      crossAxisCount: widget.screenWidth > 600 ? 4 : 2, 
                      mainAxisSpacing: 39,
                      crossAxisSpacing: 18,
                      // if the size of our screen is more than 600, make the ratio 1.2, else 1.5
                      childAspectRatio: widget.screenWidth > 600 ? 1.2 : 1.5,
                    ),
                    padding: EdgeInsets.all(16),
                    itemCount: widget.foundJobs.length,
                    itemBuilder: (context, index) {
                      final searchedJob = widget.foundJobs[index];
                      return InkWell(
                        onTap: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            // Build each JobDetialDialog based on the searched job, the jobs that are saved, screen width, and when we save a job
                            builder: (context) => JobDetailDialog(
                              searchedJob: searchedJob,
                              savedJobs: widget.savedJobs,
                              onSaved: widget.onSaved,
                              screenWidth: widget.screenWidth,
                            ),
                          );
                        },
                        child: Container(
                          width: 400,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: AppColors.mainBackground,
                          ),

                          padding: EdgeInsets.all(5),
                          child: Column(
                            children: [
                              Text(
                                searchedJob.jobTitle,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                searchedJob.companyName,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                searchedJob.jobType,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// Declare fields for the jobs searched for, the ones that get saved, onSave function for each result, and the screenWidth
// return constructors as parameters
class JobDetailDialog extends StatefulWidget {
  final Job searchedJob;
  final List<Job> savedJobs;
  final Function(Job) onSaved;
  final double screenWidth;

  const JobDetailDialog({
    required this.searchedJob,
    required this.onSaved,
    required this.savedJobs,
    required this.screenWidth
  });

  @override
  State<JobDetailDialog> createState() => _JobDetailDialogState();
}

class _JobDetailDialogState extends State<JobDetailDialog> {
  bool _isSaved = false; // set the default state of a job result to false (not saved)

// returns true or false based on the condition that the jobTitle and companyName of the saved job is the same as the job not saved
  bool isJobSaved(Job job) {
    return widget.savedJobs.any(
      (saved) =>
          saved.jobTitle == job.jobTitle &&
          saved.companyName == job.companyName,
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // set the inital value of each job based on the state if the job is saved or not 
    _isSaved = isJobSaved(widget.searchedJob);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(

      // based on screen size, make the company logo bigger
      icon: Image.network(
        widget.searchedJob.companyLogo,
        fit: BoxFit.cover,
        height: widget.screenWidth > 600 ? 300 : 200,
        width: widget.screenWidth > 600 ? 300 : 150
      ),
      backgroundColor: AppColors.scaffoldBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(8),
      ),

      title: Text(
        widget.searchedJob.jobTitle,
        style: TextStyle(color: AppColors.typicalWhite, fontSize: 15),
      ),

      content: SingleChildScrollView(
        child: SizedBox(
          height: 200,
          child: Text(
            "Job Level: ${ widget.searchedJob.jobLevel} \n"
            "${ widget.searchedJob.jobDescription}",
            style: TextStyle(color: AppColors.typicalWhite),
          ),
        ),
      ),
      actions: [
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              // if job is already saved, we remove it from our list of saved Job instances 
              // make sure we match company name and title to avoid null values
              if (isJobSaved(widget.searchedJob)) {
                widget.savedJobs.removeWhere(
                  (saved) =>
                      saved.companyName == widget.searchedJob.companyName &&
                      saved.jobTitle == widget.searchedJob.jobTitle,
                );
                // if not saved, when we call onSave, save the job
              } else {
                widget.onSaved(
                  widget.searchedJob,
                );
              }
              // update to true or false based on function for each j
              _isSaved = isJobSaved(widget.searchedJob);
            });
          },
          // if job has beens saved, update the label and colors to reflect it
          label: Text(_isSaved ? "Saved!" : "Not Saved"),
          icon: Icon(
            _isSaved ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _isSaved
                ? AppColors.mainBackground
                : AppColors.contentBackground,
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.pop(context),
          label: Text("Close"),
          icon: Icon(Icons.cancel_outlined),
        ),
      ],
    );
  }
}

// Create fields for the search controller and form field 
class JobSearch extends StatefulWidget {
  final TextEditingController searchController;
  final GlobalKey<FormState> formKey;

  const JobSearch({
    super.key,
    required this.searchController,
    required this.formKey,
  });

  @override
  State<JobSearch> createState() => _JobSearchState();
}

class _JobSearchState extends State<JobSearch> {
  late SharedPreferences myPrefs;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    init(); // call our initialization
    _setup();
  }

// wait for initialization and getting our last text value
  Future<void> _setup() async {
    await init();
    await loadText();
  }

// load and parse SharedPreferences
  Future<void> init() async {
    myPrefs = await SharedPreferences.getInstance();
  }

  // save string value 
  Future<void> saveText() async {
    await myPrefs.setString('text', widget.searchController.text);
  }

  // load string value
  // update UI to reflect it
  Future<void> loadText() async {
    String searchText = myPrefs.getString('text') ?? '';

    setState(() {
      widget.searchController.text = searchText;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: TextFormField(
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "Please Enter Some Text";
          }
          return null;
        },
        onChanged: (value) => saveText(),
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(20),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: AppColors.contentBackground,
              width: 3,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.mainBackground, width: 3),
          ),
          filled: true,
          fillColor: AppColors.typicalWhite,
          labelText: "Search for a Job!",
        ),
        keyboardType: TextInputType.text,
        controller: widget.searchController,
      ),
    );
  }
}