import 'package:flutter/widgets.dart';

/// Owns a controller for as long as its route is alive.
class ControllerScope<C extends ChangeNotifier> extends StatefulWidget {
  const ControllerScope({
    required this.create,
    required this.builder,
    super.key,
  });

  final C Function() create;
  final Widget Function(BuildContext context, C controller) builder;

  @override
  State<ControllerScope<C>> createState() => _ControllerScopeState<C>();
}

class _ControllerScopeState<C extends ChangeNotifier>
    extends State<ControllerScope<C>> {
  late final C _controller = widget.create();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
