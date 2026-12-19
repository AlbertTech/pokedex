import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/error/failures.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/auth/presentation/cubit/auth_cubit.dart';

/// Shows the signed-in trainer, or a Sign in button.
class AccountTile extends StatelessWidget {
  const AccountTile({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final user = state.user;

    if (state.status != AuthStatus.signedIn || user == null) {
      final failure = state.failure;
      return ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
        title: const Text('Sign in'),
        // Explain an expired session; a wrong password is shown on the
        // sign-in screen instead.
        subtitle: Text(
          failure is SessionExpiredFailure
              ? failure.message
              : 'Optional demo account',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.signIn),
      );
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: user.imageUrl.isEmpty
            ? null
            : CachedNetworkImageProvider(user.imageUrl),
        child: user.imageUrl.isEmpty ? const Icon(Icons.person) : null,
      ),
      title: Text(user.displayName),
      subtitle: Text(user.email),
      trailing: TextButton(
        onPressed: () => context.read<AuthCubit>().signOut(),
        child: const Text('Sign out'),
      ),
    );
  }
}
