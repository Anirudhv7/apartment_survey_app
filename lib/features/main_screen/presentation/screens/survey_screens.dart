import 'package:apartment_survey_app/features/main_screen/application/apartment/services/apratment_services.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/widgets/apartment_form.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/widgets/dd_blocks.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/widgets/dd_survey_response_widget.dart';
import 'package:flutter/material.dart';
import 'package:apartment_survey_app/features/main_screen/application/apartment/apartment.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'apartment_providers.dart';

class SurveyScreen extends StatefulHookConsumerWidget {
  const SurveyScreen({
    super.key,
  });

  // final ApartmentServices? apartmentServices;

  @override
  ConsumerState<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends ConsumerState<SurveyScreen> {
  // late final ApartmentServices apartmentServices;
  // String selectedFilter = "all";
  // String selectedBlock = "all";
  // late final Stream<List<Apartment>> apartmentsStream;
  // @override
  // void initState() {
  //   super.initState();
  //   // apartmentsStream = apartmentServices.watchApartments();
  // }
  ApartmentServices get apartmentServices {
    return ref.read(apartmentServicesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<String> selectedFilter = useState("all");
    final ValueNotifier<String> selectedBlock = useState("all");
    final AsyncValue<List<Apartment>> apartmentsAsync = ref.watch(
      apartmentsProvider,
    );
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text("Apartment Survey"),
          centerTitle: true,
        ),
        body: Column(
          children: [
            DropDownSurveyResponse(
              selectedFilter: selectedFilter.value,
              onFilterChanged: (newValue) {
                selectedFilter.value = newValue;
                // setState(() {
                //   selectedFilter = newValue;
                // });
              },
            ),
            DropDownBlocks(
              selectedBlock: selectedBlock.value,
              onBlockChanged: (newValue) {
                selectedBlock.value = newValue;
              },
            ),
            Expanded(
              child: apartmentsAsync.when(
                loading: () {
                  return Center(
                    child: CircularProgressIndicator(),
                  );
                },
                error: (error, stackTrace) {
                  return Center(child: Text("Error"));
                },
                data: (List<Apartment> apartments) {
                  List<Apartment> filteredApartments = apartments;
                  if (filteredApartments.isEmpty) {
                    return Center(
                      child: Text("No Apartments Yet."),
                    );
                  }
                  if (selectedFilter.value != "all") {
                    filteredApartments = filteredApartments.where((apartment) {
                      return apartment.status == selectedFilter.value;
                    }).toList();
                  }
                  if (selectedBlock.value != "all") {
                    filteredApartments = filteredApartments.where((
                      apartment,
                    ) {
                      return apartment.block == selectedBlock.value;
                    }).toList();
                  }
                  if (filteredApartments.isEmpty) {
                    return Center(
                      child: Text("No apartments match your filters."),
                    );
                  }

                  // List<Apartment> filteredApartments;
                  // if (asyncSnapshot.hasError == true) {
                  //   return Center(
                  //     child: Text("${asyncSnapshot.error}"),
                  //   );
                  // }
                  // if (asyncSnapshot.connectionState ==
                  //     ConnectionState.waiting) {
                  //   return Center(
                  //     child: CircularProgressIndicator(),
                  //   );
                  // }
                  // if (asyncSnapshot.hasData == false) {
                  //   return Center(
                  //     child: Text("No data available."),
                  //   );
                  // }
                  // List<Apartment> firestoreApartments = asyncSnapshot.data!;
                  // if (firestoreApartments.isEmpty) {
                  //   return Center(
                  //     child: Text("No Apartments Yet."),
                  //   );
                  // }

                  return ListView.builder(
                    itemCount: filteredApartments.length,
                    itemBuilder: (context, index) {
                      final Apartment apartment = filteredApartments[index];

                      final String job = apartment.job?.trim() ?? "";
                      final String interests =
                          apartment.interests?.trim() ?? "";

                      String displayStatus = filteredApartments[index].status;
                      Color statusColor = Colors.grey;

                      switch (displayStatus) {
                        case "interested":
                          displayStatus = "Interested";
                          statusColor = Colors.green;
                          break;
                        case "not_interested":
                          displayStatus = "Not Interested";
                          statusColor = Colors.grey;
                          break;
                        case "no_answer":
                          displayStatus = "No Answer";
                          statusColor = Colors.orange;
                          break;
                        default:
                      }
                      return Card(
                        child: ListTile(
                          title: Text(
                            "${filteredApartments[index].block} - ${filteredApartments[index].doorNumber}",
                          ),

                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                displayStatus,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              if (job.isNotEmpty)
                                Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Text(
                                    "Job: $job",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                              if (interests.isNotEmpty)
                                Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Text(
                                    "Interests: $interests",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                              if (apartment.foodPreferences?.isNotEmpty ??
                                  false)
                                Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Text(
                                    "Food Preferences: ${apartment.foodPreferences}",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                              if (apartment.foodSubscriptionStatus ==
                                      "interested" &&
                                  apartment.foodSubscriptionFrequency != null)
                                Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Text(
                                    "Food Subscription: ${apartment.foodSubscriptionFrequency![0].toUpperCase()}${apartment.foodSubscriptionFrequency!.substring(1)}",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit),
                              IconButton(
                                onPressed: () async {
                                  Apartment apartmentToDelete =
                                      filteredApartments[index];

                                  bool? confirmed = await showDialog(
                                    context: context,
                                    builder: (dialogContext) {
                                      return AlertDialog(
                                        title: Text("Delete Apartment?"),
                                        content: Text(
                                          "Are you sure you wanna Delete this Apartment ${apartmentToDelete.block}-${apartmentToDelete.doorNumber}?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(
                                                dialogContext,
                                                false,
                                              );
                                            },
                                            child: Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(
                                                dialogContext,
                                                true,
                                              );
                                            },
                                            child: Text(
                                              "Delete",
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                  if (confirmed == true && mounted) {
                                    try {
                                      await apartmentServices.deleteApartment(
                                        apartmentToDelete,
                                      );
                                    } catch (e) {
                                      if (context.mounted == true) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  "Unable to delete apartment. Please try again.",
                                                ),
                                              ),
                                            );
                                      }
                                    }
                                  }
                                },
                                icon: Icon(Icons.delete_outline),
                              ),
                            ],
                          ),

                          onTap: () async {
                            Apartment selectedApartment =
                                filteredApartments[index];
                            // Apartment? updatedApartment =
                            await showModalBottomSheet<Apartment>(
                              context: context,
                              showDragHandle: true,
                              isScrollControlled: true,
                              builder: (BuildContext sheetContext) {
                                return SafeArea(
                                  child: Padding(
                                    padding: EdgeInsetsGeometry.all(24),
                                    child: ApartmentForm(
                                      onSave: (apartment) async {
                                        await apartmentServices.updateApartment(
                                          selectedApartment,
                                          apartment,
                                        );
                                      },
                                      initialApartment: selectedApartment,
                                    ),
                                  ),
                                );
                              },
                            );
                            // if (updatedApartment != null && mounted) {
                            //   try {
                            //     await apartmentServices.updateApartment(
                            //       selectedApartment,
                            //       updatedApartment,
                            //     );
                            //   } catch (e) {
                            //     if (mounted == true) {
                            //       ScaffoldMessenger.of(context).showSnackBar(
                            //         SnackBar(
                            //           content: Text(
                            //             "Unable to update apartment. Please try again.",
                            //           ),
                            //         ),
                            //       );
                            //     }
                            //   }
                            // }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            // final Apartment? savedApartment =
            await showModalBottomSheet<Apartment>(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              builder: (BuildContext sheetContext) {
                return SafeArea(
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(24),
                    child: ApartmentForm(
                      onSave: (apartment) async {
                        await apartmentServices.addApartment(apartment);
                      },
                    ),
                  ),
                );
              },
            );
            // if (savedApartment != null && mounted) {
            //   try {
            //     await apartmentServices.addApartment(savedApartment);
            //   } catch (e) {
            //     if (mounted) {
            //       if (e is StateError) {
            //         ScaffoldMessenger.of(context).showSnackBar(
            //           SnackBar(
            //             content: Text(
            //               "This Apartment alredy exists",
            //             ),
            //           ),
            //         );
            //       } else {
            //         ScaffoldMessenger.of(context).showSnackBar(
            //           SnackBar(
            //             content: Text(
            //               "Unable to save apartment. Please try again.",
            //             ),
            //           ),
            //         );
            //       }
            //     }
            //   }
            // }
          },
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}
