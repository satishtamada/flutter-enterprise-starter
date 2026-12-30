import 'package:core_localization/core_localization.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    this.fullName,
    this.username,
    this.email,
    this.gender,
    this.imageUrl,
    this.isLoading = false,
    this.onSignIn,
    this.onSignOut,
  });

  final String? fullName;
  final String? username;
  final String? email;
  final String? gender;
  final String? imageUrl;
  final bool isLoading;
  final VoidCallback? onSignIn;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final isSignedIn = fullName != null;
    return Scaffold(
      appBar: AppBar(title: Text(strings.profileTitle)),
      body: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : isSignedIn
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      child: imageUrl == null
                          ? const Icon(Icons.person, size: 48)
                          : ClipOval(
                              child: Image.network(
                                imageUrl!,
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.person, size: 48),
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      fullName!,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('@${username ?? ''}'),
                    Text(email ?? ''),
                    if (gender != null) Text(strings.gender(gender!)),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: onSignOut,
                      child: Text(strings.signOut),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_circle_outlined, size: 56),
                    const SizedBox(height: 16),
                    Text(strings.signInToViewProfile),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onSignIn,
                      child: Text(strings.signInAction),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
