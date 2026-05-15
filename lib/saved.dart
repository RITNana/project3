import 'package:flutter/material.dart';
import 'package:project3/colors.dart';
import 'bottom_nav.dart';


// Define fields for list of saved Jobs and fpr updating the progress bar 
class SavedJobsPage extends StatefulWidget {
  final List<Job> savedJobs;
  final Function(Job, double) OnUpdateProgress;
  const SavedJobsPage({
    required this.savedJobs,
    required this.OnUpdateProgress,
  });

  @override
  State<SavedJobsPage> createState() => _SavedJobsPageState();
}
// Color class for returning colors based on progress bar value 
Color getProgressColor(double progress) {
  if (progress <= 0.20) return Colors.red;
  if (progress <= 0.50) return Colors.orange;
  if (progress <= 0.70) return Colors.yellow;
  return Colors.green;
}

class _SavedJobsPageState extends State<SavedJobsPage> {
  double tempProgress = 0.0; // progress to be updates 
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            onPressed: () {
              setState(() {});
              widget.savedJobs.clear();
            },
            child: Text("Clear Saved Jobs"),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: widget.savedJobs.length,
            itemBuilder: (context, index) {
              final job = widget.savedJobs[index];
              return Container(
                width: 200,
                padding: EdgeInsets.all(10),
                margin: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.contentBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListTile(
                  title: Text(
                    "${job.jobTitle}",
                    style: TextStyle(color: AppColors.typicalWhite),
                  ),
                  subtitle: Text(
                    "${job.companyName}",
                    style: TextStyle(color: AppColors.typicalWhite),
                  ),
                  trailing: IconButton(
                    onPressed: () {
                      setState(() {
                        widget.savedJobs.removeAt(index);
                      });
                    },
                    icon: Icon(Icons.cancel_outlined),
                  ),
                  leading: Image.network('${job.companyLogo}'),

                  onTap: () {
                    tempProgress =
                        job.progress; 
                    showDialog(
                      context: context,
                      // With AI - StatefulBuilder - Creating a Widget that doesn't involve creating a separate Stateful Widget Class 
                      // Using Statebuilder we return an Alert Dialog
                      builder: (context) => StatefulBuilder(
                        builder: (context, setDialogState) {
                          return AlertDialog(
                            backgroundColor: AppColors.scaffoldBackground,
                            title: Text(
                              "Application Completion Rate",
                              style: TextStyle(color: AppColors.typicalWhite),
                            ),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${(tempProgress * 100).toInt()}%", // multiply by 100 and make it an integer
                                  style: TextStyle(
                                    color: getProgressColor(tempProgress),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24,
                                  ),
                                ),
                                Slider(
                                  value: tempProgress,
                                  onChanged: (value) {
                                    setDialogState(
                                      () => tempProgress = value, // update tempProgress with value
                                    ); 
                                  },
                                  min: 0.0,
                                  max: 1.0,
                                  divisions: 10,
                                  thumbColor: AppColors.mainBackground,
                                  activeColor: getProgressColor(tempProgress),
                                ),
                              ],
                            ),
                            actions: [
                              // Save Button to save state and cancel button to leave dialog
                              ElevatedButton(
                                onPressed: () {
                                  widget.OnUpdateProgress(
                                    job,
                                    tempProgress,
                                  ); //  save to NavigationPage
                                  setState(
                                    () {},
                                  ); // rebuild SavedJobsPage to reflect new color
                                  Navigator.pop(context);
                                },
                                child: Text("Save"),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text("Cancel"),
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}