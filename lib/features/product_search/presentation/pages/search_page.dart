import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:technical_test/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:technical_test/features/cart/presentation/bloc/performance_toggle_cubit.dart';
import 'package:technical_test/features/cart/presentation/pages/cart_page.dart';
import 'package:technical_test/features/product_search/presentation/bloc/product_search_bloc.dart';
import 'package:technical_test/features/product_search/presentation/widgets/product_grid.dart';
import 'package:technical_test/features/product_search/presentation/widgets/product_search_delegate.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homecenter'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _openSearch(context),
          ),
          _buildCartBadge(context),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: BlocBuilder<ProductSearchBloc, ProductSearchState>(
            builder: (context, state) {
              return switch (state) {
                ProductSearchInitial() => _buildEmptyState(),
                ProductSearchLoading() => _buildLoadingState(),
                ProductSearchLoaded() => _buildLoadedState(context, state),
                ProductSearchError() => _buildErrorState(context, state),
              };
            },
          ))
        ],
      ),
    );
  }

  Widget _buildCartBadge(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final count = state is CartLoaded ? state.totalItems : 0;

        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            child: IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartPage()),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPerformanceToggle() {
    return BlocBuilder<PerformanceToggleCubit, bool>(
      builder: (context, isHeavy) {
        return Container(
          color: isHeavy
              ? Colors.red.shade50
              : Colors.green.shade50,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isHeavy
                      ? 'Jank ON — bloquea hilo principal'
                      : 'Jank OFF — usa isolate (compute)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isHeavy ? Colors.red.shade700 : Colors.green.shade700,
                  ),
                ),
              ),
              Switch(
                value: isHeavy,
                activeThumbColor: Colors.red.shade500,
                activeTrackColor: Colors.red.shade200,
                inactiveThumbColor: Colors.green.shade500,
                inactiveTrackColor: Colors.green.shade200,
                onChanged: (_) {
                  context.read<PerformanceToggleCubit>().toggle();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Busca productos',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Usa el icono de búsqueda para empezar',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildLoadedState(BuildContext context, ProductSearchLoaded state) {
    if (state.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No se encontraron resultados para "${state.query}"',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildPerformanceToggle(),
        Expanded(
          child: ProductGrid(
            products: state.products,
            isLoadingMore: state.isLoadingMore,
            hasNextPage: state.hasNextPage,
            onLoadMore: () {
              context.read<ProductSearchBloc>().add(const NextPageRequested());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, ProductSearchError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                context
                    .read<ProductSearchBloc>()
                    .add(const SearchCleared());
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Intentar de nuevo'),
            ),
          ],
        ),
      ),
    );
  }

  void _openSearch(BuildContext context) async {
    final result = await showSearch<String>(
      context: context,
      delegate: ProductSearchDelegate(),
    );

    if (result != null && result.isNotEmpty && context.mounted) {
      context.read<ProductSearchBloc>().add(SearchSubmitted(result));
    }
  }
}