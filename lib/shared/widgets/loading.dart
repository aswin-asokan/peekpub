import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppStyles.feedbackInset),
        child: CircularProgressIndicator(color: context.colorScheme.primary),
      ),
    );
  }
}

/// Shows [Loading] until the enclosing route transition finishes so heavy
/// pages animate smoothly on push.
class DeferredRouteBody extends StatefulWidget {
  const DeferredRouteBody({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  State<DeferredRouteBody> createState() => _DeferredRouteBodyState();
}

class _DeferredRouteBodyState extends State<DeferredRouteBody> {
  bool _ready = false;
  Animation<double>? _animation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      _ready = true;
      return;
    }
    if (_animation != animation) {
      _animation?.removeStatusListener(_onStatusChanged);
      _animation = animation..addStatusListener(_onStatusChanged);
    }
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _animation?.removeStatusListener(_onStatusChanged);
      setState(() => _ready = true);
    }
  }

  @override
  void dispose() {
    _animation?.removeStatusListener(_onStatusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _ready ? widget.builder(context) : const Loading();
}
