import 'package:apartment_survey_app/features/main_screen/presentation/widgets/survey_checklist.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/widgets/text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:apartment_survey_app/features/main_screen/application/apartment/apartment.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class ApartmentForm extends StatefulHookWidget {
  final Apartment? initialApartment;
  final Future<void> Function(Apartment) onSave;
  const ApartmentForm({
    super.key,
    this.initialApartment,
    required this.onSave,
  });

  @override
  State<ApartmentForm> createState() => _ApartmentFormState();
}

class _ApartmentFormState extends State<ApartmentForm> {
  String? selectedStatus;
  String? errorMessage;

  // final TextEditingController blockController = TextEditingController();
  // final TextEditingController doorNumberController = TextEditingController();
  // final TextEditingController interestsController = TextEditingController();
  // final TextEditingController jobController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialApartment != null) {
      selectedStatus = widget.initialApartment!.status;
      // blockController.text = widget.initialApartment!.block;
      // doorNumberController.text = widget.initialApartment!.doorNumber
      //     .toString();
      // interestsController.text = widget.initialApartment!.interests ?? "";
      // jobController.text = widget.initialApartment!.job ?? "";
    }
  }

  // @override
  // void dispose() {
  //   blockController.dispose();
  //   // doorNumberController.dispose();
  //   // interestsController.dispose();
  //   // jobController.dispose();

  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    final TextEditingController jobController = useTextEditingController(
      text: widget.initialApartment?.job ?? "",
    );
    final TextEditingController interestsController = useTextEditingController(
      text: widget.initialApartment?.interests ?? "",
    );
    final TextEditingController doorNumberController = useTextEditingController(
      text: widget.initialApartment?.doorNumber.toString() ?? "",
    );
    final TextEditingController blockController = useTextEditingController(
      text: widget.initialApartment?.block ?? "",
    );
    final ValueNotifier<String> saveStatus = useState("idle");

    final TextEditingController foodPreferencesController =
        useTextEditingController(
          text: widget.initialApartment?.foodPreferences ?? "",
        );

    final ValueNotifier<String> foodSubscriptionStatus = useState(
      widget.initialApartment?.foodSubscriptionStatus ?? "no_answer",
    );
    final ValueNotifier<String?> foodSubscriptionFrequency = useState(
      widget.initialApartment?.foodSubscriptionFrequency,
    );

    final AnimationController colorAnimationController = useAnimationController(
      duration: Duration(milliseconds: 350),
    );

    Color targetColor = Colors.blueAccent;
    if (saveStatus.value == "success") {
      targetColor = Colors.greenAccent;
    }
    if (saveStatus.value == "failed") {
      targetColor = Colors.redAccent;
    }

    Color defaultColor = Theme.of(context).colorScheme.primary;

    final Animation<Color?> buttonColorAnimation = ColorTween(
      begin: defaultColor,
      end: targetColor,
    ).animate(colorAnimationController);

    final Color? animatedButtonColor = useAnimation(buttonColorAnimation);

    String buttonText;
    if (widget.initialApartment != null) {
      buttonText = "Update Apartment";
    } else {
      buttonText = "Save Apartment";
    }
    if (saveStatus.value == "saving") {
      buttonText = "Saving...";
    }
    if (saveStatus.value == "success") {
      buttonText = "Saved!";
    }
    if (saveStatus.value == "failed") {
      buttonText = "Retry Save";
    }

    Future<void> saveApartment() async {
      if (saveStatus.value == "saving" || saveStatus.value == "success") {
        return;
      }
      String block;
      int? nums;
      String hobbies;
      String job;
      String foodPreferences;
      block = blockController.text.trim().toUpperCase();
      nums = int.tryParse(doorNumberController.text);
      hobbies = interestsController.text;
      job = jobController.text;
      foodPreferences = foodPreferencesController.text;

      if (nums == null || nums <= 0) {
        setState(() {
          errorMessage = "Please enter a valid Door Number.";
        });

        return;
      }
      if (block.trim().isEmpty) {
        setState(() {
          errorMessage = "Please enter a valid Block.";
        });

        return;
      }
      if (selectedStatus == null) {
        setState(() {
          errorMessage = "Please enter a valid Response.";
        });

        return;
      }
      setState(() {
        errorMessage = null;
      });
      final Apartment apartment = Apartment(
        block: block,
        doorNumber: nums,
        status: selectedStatus!,
        interests: hobbies,
        job: job,
        foodPreferences: foodPreferences,
        foodSubscriptionStatus: foodSubscriptionStatus.value,
        foodSubscriptionFrequency: foodSubscriptionStatus.value == "interested"
            ? foodSubscriptionFrequency.value
            : null,
      );
      saveStatus.value = "saving";

      try {
        await widget.onSave(apartment);

        if (!mounted) return;

        saveStatus.value = "success";
        await colorAnimationController.forward(from: 0.0);
        await Future.delayed(Duration(milliseconds: 600));
        if (!context.mounted) return;
        {
          Navigator.pop(context);
        }
      } catch (e) {
        if (!mounted) return;

        saveStatus.value = "failed";
        colorAnimationController.forward(from: 0.0);

        setState(() {
          errorMessage = "Unable to save apartment. Please try again.";
        });
      }
      // try {
      //   await widget.onSave(apartment);
      //   if (mounted) {
      //     Navigator.pop(context, apartment);
      //   }
      // } catch (e) {
      //   if (mounted) {
      //     setState(() {
      //       errorMessage = "Unable to save apartment. Please try again.";
      //     });
      //   }
      // }
    }

    return SizedBox(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.initialApartment != null
              ? Text("Edit Apartment")
              : Text("Add Apartment"),
          SizedBox(height: 16),
          Row(
            children: [
              ApartmentTextField(
                controller: blockController,
                label: "Block",
                readOnly: widget.initialApartment != null,
              ),

              SizedBox(width: 12),

              ApartmentTextField(
                label: "Door Number",
                keyboardType: TextInputType.number,
                controller: doorNumberController,
                readOnly: widget.initialApartment != null,
              ),
            ],
          ),

          SizedBox(
            height: 16,
          ),

          Row(
            children: [
              ApartmentTextField(
                label: "Interests",
                controller: interestsController,
              ),

              SizedBox(width: 12),

              ApartmentTextField(
                label: "Job",
                controller: jobController,
              ),
            ],
          ),

          SizedBox(
            height: 16,
          ),

          Row(
            children: [
              ApartmentTextField(
                label: "Food Preferences",
                controller: foodPreferencesController,
              ),
            ],
          ),

          SizedBox(height: 16),

          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (sheetContext) => StatefulBuilder(
                  builder:
                      (
                        BuildContext context,
                        void Function(void Function()) setModalState,
                      ) {
                        return SafeArea(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  title: Text("Interested"),
                                  onTap: () {
                                    setModalState(() {
                                      foodSubscriptionStatus.value =
                                          "interested";
                                    });
                                  },
                                  trailing:
                                      foodSubscriptionStatus.value ==
                                          "interested"
                                      ? Icon(
                                          Icons.check_circle,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        )
                                      : null,
                                ),

                                ListTile(
                                  title: Text("Not Interested"),
                                  onTap: () {
                                    setModalState(() {
                                      foodSubscriptionStatus.value =
                                          "not_interested";
                                      foodSubscriptionFrequency.value = null;
                                    });
                                    if (mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                  },
                                  trailing:
                                      foodSubscriptionStatus.value ==
                                          "not_interested"
                                      ? Icon(
                                          Icons.check_circle,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        )
                                      : null,
                                ),
                                ListTile(
                                  title: Text("No Answer"),
                                  onTap: () {
                                    setModalState(
                                      () {
                                        foodSubscriptionStatus.value =
                                            "no_answer";
                                        foodSubscriptionFrequency.value = null;
                                      },
                                    );

                                    Navigator.pop(sheetContext);
                                  },
                                  trailing:
                                      foodSubscriptionStatus.value ==
                                          "no_answer"
                                      ? Icon(
                                          Icons.check_circle,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        )
                                      : null,
                                ),
                                if (foodSubscriptionStatus.value ==
                                    "interested")
                                  Column(
                                    children: [
                                      const Divider(),

                                      const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: Text(
                                          "Subscription Frequency",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),

                                      // Daily
                                      ListTile(
                                        title: const Text("Daily"),
                                        onTap: () {
                                          setModalState(() {
                                            foodSubscriptionFrequency.value =
                                                "daily";
                                          });

                                          Navigator.pop(sheetContext);
                                        },
                                        trailing:
                                            foodSubscriptionFrequency.value ==
                                                "daily"
                                            ? Icon(
                                                Icons.check_circle,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              )
                                            : null,
                                      ),

                                      // Weekly
                                      ListTile(
                                        title: const Text("Weekly"),
                                        onTap: () {
                                          setModalState(() {
                                            foodSubscriptionFrequency.value =
                                                "weekly";
                                          });

                                          Navigator.pop(sheetContext);
                                        },
                                        trailing:
                                            foodSubscriptionFrequency.value ==
                                                "weekly"
                                            ? Icon(
                                                Icons.check_circle,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              )
                                            : null,
                                      ),

                                      // Monthly
                                      ListTile(
                                        title: const Text("Monthly"),
                                        onTap: () {
                                          setModalState(() {
                                            foodSubscriptionFrequency.value =
                                                "monthly";
                                          });

                                          Navigator.pop(sheetContext);
                                        },
                                        trailing:
                                            foodSubscriptionFrequency.value ==
                                                "monthly"
                                            ? Icon(
                                                Icons.check_circle,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ),
                              ],
                              // child: Text("Select Food Subscription"),
                            ),
                          ),
                        );
                      },
                ),
              );
            },
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Food Subscription",
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        if (foodSubscriptionStatus.value == "interested" &&
                            foodSubscriptionFrequency.value != null)
                          Text(foodSubscriptionFrequency.value!.toUpperCase()),
                        SizedBox(height: 4),
                        Text(
                          foodSubscriptionStatus.value == "no_answer"
                              ? "No Answer"
                              : foodSubscriptionStatus.value == "not_interested"
                              ? "Not Interested"
                              : "Interested",
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 16),

          SurveyResponse(
            onStatusChanged: (newStatus) {
              setState(() {
                selectedStatus = newStatus;
              });
            },
            selectedStatus: selectedStatus,
          ),

          SizedBox(height: 12),

          if (errorMessage != null)
            Text(
              errorMessage!,
              style: TextStyle(color: Colors.red),
            ),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed:
                  (saveStatus.value == "saving") ||
                      (saveStatus.value == "success")
                  ? null
                  : saveApartment,

              style: FilledButton.styleFrom(
                backgroundColor: animatedButtonColor,
                disabledBackgroundColor: animatedButtonColor,
                disabledForegroundColor: Colors.black87,
              ),
              child: Text(buttonText),

              // child: widget.initialApartment != null
              //     ? Text("Update Apartment")
              //     : Text("Save Apartment"),
            ),
          ),
        ],
      ),
    );
  }
}
