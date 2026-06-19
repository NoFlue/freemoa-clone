import 'package:flutter/material.dart';
import 'package:riverpod/riverpod.dart';

import 'app_state.dart';

class AppScope extends StatefulWidget {
  const AppScope({required this.child, super.key});

  final Widget child;

  static AppState watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AppStateScope>();
    assert(scope != null, 'AppScope가 위젯 트리에 없습니다.');
    return scope!.notifier!.value;
  }

  static AppController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_AppStateScope>();
    assert(scope != null, 'AppScope가 위젯 트리에 없습니다.');
    return scope!.container.read(appControllerProvider.notifier);
  }

  static AppState readState(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_AppStateScope>();
    assert(scope != null, 'AppScope가 위젯 트리에 없습니다.');
    return scope!.container.read(appControllerProvider);
  }

  @override
  State<AppScope> createState() => _AppScopeState();
}

class _AppScopeState extends State<AppScope> {
  late final ProviderContainer _container;
  late final ValueNotifier<AppState> _stateNotifier;
  ProviderSubscription<AppState>? _subscription;

  @override
  void initState() {
    super.initState();
    _container = ProviderContainer();
    _stateNotifier = ValueNotifier(_container.read(appControllerProvider));
    _subscription = _container.listen<AppState>(appControllerProvider, (
      previous,
      next,
    ) {
      _stateNotifier.value = next;
    });
  }

  @override
  void dispose() {
    _subscription?.close();
    _stateNotifier.dispose();
    _container.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AppStateScope(
      container: _container,
      notifier: _stateNotifier,
      child: widget.child,
    );
  }
}

class _AppStateScope extends InheritedNotifier<ValueNotifier<AppState>> {
  const _AppStateScope({
    required this.container,
    required super.notifier,
    required super.child,
  });

  final ProviderContainer container;
}
