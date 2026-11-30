import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() =>
      _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  late Future<List<Education>> _educationsFuture;

  // Store education data locally
  List<Education> _educations = [];

  @override
  void initState() {
    super.initState();
    _educationsFuture = context.read<ApiClient>().getEducations();
  }

  // Reload education data
  Future<void> _reload() async {
    final future = context.read<ApiClient>().getEducations();

    setState(() {
      _educationsFuture = future;
    });
    await future;
  }

  // Toggle star status
  void _toggleStar(int index) {
    setState(() {
      final education = _educations[index];

      _educations[index] = education.copyWith(
        starredBy: !education.starredBy,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements: Education'),
      ),
      drawer: const LeftDrawer(),

      body: FutureBuilder<List<Education>>(
        future: _educationsFuture,

        builder: (context, snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Error state
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Failed to load education: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // Get education data
          if (_educations.isEmpty && snapshot.hasData) {
            _educations = List.from(snapshot.data!);
          }

          // Handle empty education
          if (_educations.isEmpty) {
            return RefreshIndicator(
              onRefresh: _reload,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: const Center(
                    child: Text('No education found.'),
                  ),
                ),
              ),
            );
          }

          // Display education list
          return RefreshIndicator(
            onRefresh: _reload,

            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: _educations.length,

              itemBuilder: (context, index) {
                final education = _educations[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),

                  child: ListTile(
                    title: Text(education.title),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(education.year),
                        const SizedBox(height: 4),
                        Text(education.description),
                      ],
                    ),

                    isThreeLine: true,

                    // Star icon
                    trailing: IconButton(
                      icon: Icon(
                        education.starredBy
                            ? Icons.star
                            : Icons.star_border,
                        color: education.starredBy
                            ? Colors.amber
                            : Colors.grey,
                        size: 28,
                      ),

                      onPressed: () {
                        _toggleStar(index);
                      },

                      tooltip: education.starredBy
                          ? 'Remove star'
                          : 'Add star',
                    ),

                    // Navigate to education details
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EducationDetailScreen(
                            education: education,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}