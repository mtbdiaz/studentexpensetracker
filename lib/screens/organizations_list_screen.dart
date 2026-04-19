import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/core/providers/data_provider.dart';
import '/widgets/common/organization_card.dart';
import '/widgets/common/loading_skeleton.dart';
import '/widgets/common/empty_state.dart';

class OrganizationsListScreen extends StatefulWidget {
  final bool showFinancials;

  const OrganizationsListScreen({super.key, this.showFinancials = true});

  @override
  State<OrganizationsListScreen> createState() => _OrganizationsListScreenState();
}

class _OrganizationsListScreenState extends State<OrganizationsListScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DataProvider>(context, listen: false).loadOrganizations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);

    // Filter organizations based on search query
    final filteredOrganizations = dataProvider.organizations
        .where((org) => org.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Organizations')),
      body: RefreshIndicator(
        onRefresh: dataProvider.loadOrganizations,
        child: dataProvider.isLoading
            ? const LoadingSkeleton()
            : Column(
                children: [
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search organizations...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                      ),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                  // Organizations List
                  Expanded(
                    child: filteredOrganizations.isEmpty && _searchQuery.isNotEmpty
                        ? const EmptyState(
                            title: "No organizations found",
                            subtitle: "Try adjusting your search query.",
                          )
                        : filteredOrganizations.isEmpty
                            ? const EmptyState(
                                title: "No organizations yet",
                                subtitle: "There's no organization to see here.",
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: filteredOrganizations.length,
                                itemBuilder: (context, index) {
                                  final org = filteredOrganizations[index];
                                  return OrganizationCard(
                                    org: org,
                                    onTap: () => Navigator.pushNamed(
                                      context,
                                      '/organization-details',
                                      arguments: org,
                                    ),
                                    showFinancials: widget.showFinancials,
                                  );
                                },
                              ),
                  ),
                ],
              ),
      ),
    );
  }
}