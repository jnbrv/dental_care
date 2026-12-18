
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/view_models/auth.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class DentalCareApp extends StatefulWidget {
  const DentalCareApp({super.key});

  @override
  State<DentalCareApp> createState() => _DentalCareAppState();
}

class _DentalCareAppState extends State<DentalCareApp> {
  late final AuthViewModel _authViewModel;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    _authViewModel = AuthViewModel();
    _router = AppRouter.createRouter(_authViewModel);
  }

  @override
  void dispose() {
    _router.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthViewModel>.value(
      value: _authViewModel,
      child: MaterialApp.router(
        title: 'DentalCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
