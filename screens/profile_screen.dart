import 'package:flutter/material.dart';
import 'package:flutter_application_1/constants.dart';
import 'package:flutter_application_1/models/usermodel.dart';
import 'package:flutter_application_1/profile_provider.dart';
import 'package:flutter_application_1/screens/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The "LinkedIn-style" profile screen.
/// It's responsive and uses [LayoutBuilder] to adjust its layout.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get the current user's profile data.
    final user = ref.watch(profileProvider);

    if (user == null) {
      // This shouldn't happen if ProfileScreen is protected by auth,
      // but it's good practice.
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('User not found.')),
      );
    }

    return Scaffold(
      // Use a CustomScrollView for the collapsing header effect
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            // Actions
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  // TODO: Navigate to Edit Profile Screen
                },
              ),
              IconButton(
                icon: const Icon(Icons.logout_outlined),
                onPressed: () {
                  // Show confirmation dialog before logging out
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(
                          child: const Text('Cancel'),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                        TextButton(
                          child: const Text('Logout'),
                          onPressed: () {
                            Navigator.of(ctx).pop(); // Close dialog
                            ref.read(authProvider.notifier).logout();
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            // The flexible space contains the banner and profile picture
            flexibleSpace: FlexibleSpaceBar(
              background: _buildProfileHeader(context, user),
            ),
          ),
          // The rest of the profile content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              // Use LayoutBuilder to make the content responsive
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // On wider screens (tablet/web), show a 2-column layout.
                  if (constraints.maxWidth > 700) {
                    return _buildWideLayout(context, user);
                  } else {
                    // On mobile, show a single-column layout.
                    return _buildNarrowLayout(context, user);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the header with banner and circular profile picture.
  Widget _buildProfileHeader(BuildContext context, UserModel user) {
    final theme = Theme.of(context);
    final profileImageUrl =
        user.profileImageUrl ??
        'https://placehold.co/400x400/${theme.colorScheme.primary.value.toRadixString(16).substring(2)}/${theme.colorScheme.onPrimary.value.toRadixString(16).substring(2)}?text=${user.name.substring(0, 2).toUpperCase()}';

    return Stack(
      fit: StackFit.expand,
      children: [
        // --- Banner Image ---
        Container(
          color: theme.colorScheme.primary.withOpacity(0.1),
          // Placeholder banner
          child: Image.network(
            'https://placehold.co/1200x400/bluegrey/white?text=TruckerLink',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Container(color: theme.colorScheme.primaryContainer),
          ),
        ),
        // --- Profile Picture (positioned) ---
        Positioned(
          bottom: -40, // Half of the CircleAvatar's radius
          left: AppConstants.defaultPadding * 2,
          child: CircleAvatar(
            radius: 50,
            backgroundColor: theme.scaffoldBackgroundColor,
            child: CircleAvatar(
              radius: 46,
              backgroundImage: NetworkImage(profileImageUrl),
              onBackgroundImageError: (exception, stackTrace) =>
                  const Icon(Icons.person),
            ),
          ),
        ),
        // --- Name & Title (positioned) ---
        Positioned(
          bottom: 10,
          left: 140, // (Avatar radius * 2) + padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  shadows: [const Shadow(blurRadius: 2, color: Colors.black54)],
                ),
              ),
              Text(
                user.role.name.toUpperCase(), // "DRIVER", "OWNER", etc.
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white70,
                  shadows: [const Shadow(blurRadius: 1, color: Colors.black38)],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Single-column layout for mobile.
  Widget _buildNarrowLayout(BuildContext context, UserModel user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40), // Space for overlapping profile pic
        _buildAboutCard(context, user),
        const SizedBox(height: AppConstants.defaultPadding),
        // Show role-specific cards
        _buildRoleSpecificCard(context, user),
        const SizedBox(height: AppConstants.defaultPadding),
        _buildRatingsCard(context, user),
      ],
    );
  }

  /// Two-column layout for tablet/web.
  Widget _buildWideLayout(BuildContext context, UserModel user) {
    return Column(
      children: [
        const SizedBox(height: 40), // Space for overlapping profile pic
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column (Main)
            Expanded(
              flex: 2,
              child: Column(
                children: [
                  _buildAboutCard(context, user),
                  const SizedBox(height: AppConstants.defaultPadding),
                  _buildRoleSpecificCard(context, user),
                ],
              ),
            ),
            const SizedBox(width: AppConstants.defaultPadding),
            // Right Column (Sidebar)
            Expanded(
              flex: 1,
              child: Column(children: [_buildRatingsCard(context, user)]),
            ),
          ],
        ),
      ],
    );
  }

  /// "About" card
  Widget _buildAboutCard(BuildContext context, UserModel user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contact Info', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppConstants.defaultPadding),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(user.email),
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(user.mobile),
            ),
          ],
        ),
      ),
    );
  }

  /// "Ratings" card (placeholder)
  Widget _buildRatingsCard(BuildContext context, UserModel user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ratings & Reviews',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            const Center(
              child: Text(
                '// TODO: Implement rating display',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows "Vehicles" for Owners or "Licence" for Drivers.
  Widget _buildRoleSpecificCard(BuildContext context, UserModel user) {
    if (user is DriverModel) {
      return _buildDriverLicenceCard(context, user);
    }
    if (user is OwnerModel) {
      return _buildOwnerVehiclesCard(context, user);
    }
    // Customer has no specific card
    return Container();
  }

  /// Card to show Driver's licence info.
  Widget _buildDriverLicenceCard(BuildContext context, DriverModel driver) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Driver Licence',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: const Text('Licence Number'),
              subtitle: Text(driver.licenceNumber),
            ),
            ListTile(
              leading: const Icon(Icons.file_present_outlined),
              title: const Text('View Licence File'),
              trailing: const Icon(Icons.open_in_new),
              onTap: () {
                // TODO: Implement view file logic (e.g., launch url)
                debugPrint('Opening file: ${driver.licenceFileUrl}');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Card to show Owner's list of vehicles.
  Widget _buildOwnerVehiclesCard(BuildContext context, OwnerModel owner) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Vehicles (${owner.vehicles.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            if (owner.vehicles.isEmpty)
              const Center(child: Text('No vehicles added yet.')),
            // List of vehicles
            ...owner.vehicles.map(
              (vehicle) => ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(vehicle.imageUrls.first),
                  onBackgroundImageError: (e, s) =>
                      const Icon(Icons.local_shipping),
                ),
                title: Text(vehicle.registrationNumber),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () {
                  // TODO: Navigate to Vehicle Details Screen
                },
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Center(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add New Vehicle'),
                onPressed: () {
                  // TODO: Show "Add Vehicle" form
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
