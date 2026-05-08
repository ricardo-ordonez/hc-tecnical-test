import 'package:flutter/material.dart';
import 'package:technical_test/core/constants/app_constants.dart';

class ProductSearchDelegate extends SearchDelegate<String> {
  ProductSearchDelegate()
      : super(
    searchFieldLabel: 'Buscar productos...',
    searchFieldStyle: const TextStyle(fontSize: 16),
  );

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final currentQuery = query;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      close(context, currentQuery);
    });
    return const Center(child: CircularProgressIndicator());
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = query.isEmpty
        ? AppConstants.searchSuggestions
        : AppConstants.searchSuggestions
        .where(
          (s) => s.toLowerCase().contains(query.toLowerCase()),
    )
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        final queryLower = query.toLowerCase();
        final suggestionLower = suggestion.toLowerCase();
        final matchStart = suggestionLower.indexOf(queryLower);

        return ListTile(
          leading: const Icon(Icons.search),
          title: matchStart >= 0 && query.isNotEmpty
              ? RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyLarge,
              children: [
                TextSpan(
                  text: suggestion.substring(0, matchStart),
                ),
                TextSpan(
                  text: suggestion.substring(
                    matchStart,
                    matchStart + query.length,
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: suggestion.substring(matchStart + query.length),
                ),
              ],
            ),
          )
              : Text(suggestion),
          onTap: () => close(context, suggestion),
        );
      },
    );
  }
}