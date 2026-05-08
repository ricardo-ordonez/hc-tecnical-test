import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:technical_test/core/di/service_locator.dart';
import 'package:technical_test/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:technical_test/features/cart/presentation/bloc/performance_toggle_cubit.dart';
import 'package:technical_test/features/product_search/presentation/bloc/product_search_bloc.dart';
import 'package:technical_test/features/product_search/presentation/pages/search_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const HomecenterApp());
}

class HomecenterApp extends StatelessWidget {
  const HomecenterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ProductSearchBloc>()),
        BlocProvider(create: (_) => sl<CartBloc>()..add(const CartStarted())),
        BlocProvider(
          create: (_) => sl<PerformanceToggleCubit>(),
        ),
      ],
      child: MaterialApp(
        title: 'Homecenter',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.blue,
          useMaterial3: true,
          brightness: Brightness.light,
        ),
        home: const SearchPage(),
      ),
    );
  }
}
