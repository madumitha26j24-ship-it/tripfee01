import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'data/visit_storage.dart';
import 'screens/home_shell.dart';
import 'state/tripfee_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = TripfeeController(storage: SharedPreferencesVisitStorage());
  runApp(TripfeeApp(controller: controller));
}

class TripfeeApp extends StatefulWidget {
  const TripfeeApp({super.key, this.controller});

  final TripfeeController? controller;

  @override
  State<TripfeeApp> createState() => _TripfeeAppState();
}

class _TripfeeAppState extends State<TripfeeApp> {
  late final TripfeeController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? TripfeeController(storage: InMemoryVisitStorage());
    _controller.load();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Tripfee – Office Visit Cost Planner',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.themeMode,
          home: HomeShell(controller: _controller),
        );
      },
    );
  }
}
