import 'package:clips_tack/features/app_lock/presentation/cubit/app_lock_cubit.dart';
import 'package:clips_tack/features/app_lock/presentation/cubit/app_lock_state.dart';
import 'package:clips_tack/features/app_lock/presentation/screen/app_lock_screen.dart';
import 'package:clips_tack/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppLockGate extends StatefulWidget {
  const AppLockGate({required this.child, super.key});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<AppLockCubit>().load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      context.read<AppLockCubit>().lockIfEnabled();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (context) {
            return BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) => previous != current,
              listener: (context, authState) {
                final appLockCubit = context.read<AppLockCubit>();

                authState.whenOrNull(
                  authenticated: (_) => appLockCubit.lockIfEnabled(),
                  unauthenticated: appLockCubit.unlockSession,
                );
              },
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, authState) {
                  final isAuthenticated = authState.maybeWhen(
                    authenticated: (_) => true,
                    orElse: () => false,
                  );

                  return BlocBuilder<AppLockCubit, AppLockState>(
                    builder: (context, lockState) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          widget.child,
                          if (isAuthenticated &&
                              !lockState.isLoading &&
                              lockState.isEnabled &&
                              lockState.isLocked)
                            const AppLockScreen(),
                        ],
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
