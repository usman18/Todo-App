import 'package:material_ui/material_ui.dart';
import 'TodoScreen.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
        return Scaffold(
                appBar: AppBar(
                        title: Text(
                                'Todo App'
                        ),
                        backgroundColor: Colors.black54,
                ),
                body: const TodoScreen(),
        );
  }
}
