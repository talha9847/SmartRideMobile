import 'package:flutter/material.dart';
import 'package:flutter_application_1/constants.dart';
import 'package:flutter_application_1/custome_text_feild.dart';
import 'package:flutter_application_1/responsive_layout.dart';
import 'package:flutter_application_1/screens/auth_provider.dart';
import 'package:flutter_application_1/validators.dart';
import 'package:flutter_application_1/vehicle_sub_form_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

// Dependency

/// A helper class to manage the state of each dynamic vehicle form.
/// This is not a widget, just a state holder.
class VehicleFormState {
  final int index;
  final regNoController = TextEditingController();
  // We just store the "file name" as a stub.
  // In a real app, this would be List<File> or List<Uint8List>.
  final image1 = StateProvider<String?>((ref) => null);
  final image2 = StateProvider<String?>((ref) => null);
  final image3 = StateProvider<String?>((ref) => null);

  VehicleFormState(this.index);

  void dispose() {
    regNoController.dispose();
  }
}

/// Provider for the selected user role on the signup screen.
final selectedRoleProvider = StateProvider<UserRole?>(
  (ref) => UserRole.customer,
);

/// Provider to hold the list of dynamic vehicle form states.
final vehicleFormsProvider =
    StateNotifierProvider<VehicleFormsNotifier, List<VehicleFormState>>((ref) {
      return VehicleFormsNotifier();
    });

class VehicleFormsNotifier extends StateNotifier<List<VehicleFormState>> {
  VehicleFormsNotifier() : super([]);

  /// Updates the number of vehicle forms.
  void updateVehicleCount(int count) {
    // Dispose old controllers
    for (var form in state) {
      form.dispose();
    }
    // Create a new list
    state = List.generate(count, (index) => VehicleFormState(index));
  }

  @override
  void dispose() {
    for (var form in state) {
      form.dispose();
    }
    super.dispose();
  }
}

/// The main Signup Screen.
/// It's a [ConsumerStatefulWidget] to manage the [GlobalKey] and [TextEditingController]s.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for common fields
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();

  // Controllers for Driver-specific fields
  final _licenceNoController = TextEditingController();

  // Controller for Owner-specific field
  final _vehicleCountController = TextEditingController(text: '0');

  // Provider for the picked licence file (stub)
  final _licenceFileProvider = StateProvider<String?>((ref) => null);

  @override
  void initState() {
    super.initState();
    // Add a listener to update the vehicle forms provider when the count changes.
    _vehicleCountController.addListener(_updateVehicleCount);
  }

  void _updateVehicleCount() {
    final count = int.tryParse(_vehicleCountController.text) ?? 0;
    ref
        .read(vehicleFormsProvider.notifier)
        .updateVehicleCount(count.clamp(0, 20)); // Limit to 20
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _licenceNoController.dispose();
    _vehicleCountController.removeListener(_updateVehicleCount);
    _vehicleCountController.dispose();
    // Dispose the vehicle forms state
    ref.read(vehicleFormsProvider.notifier).dispose();
    super.dispose();
  }

  /// Handles the final signup submission.
  Future<void> _submitSignup() async {
    if (!_formKey.currentState!.validate()) {
      // Show error if form is invalid
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the errors in the form.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final role = ref.read(selectedRoleProvider);
    if (role == null) return;

    // Collect all data
    final name = _nameController.text;
    final email = _emailController.text;
    final mobile = _mobileController.text;
    final password = _passwordController.text;

    // Collect role-specific data
    String? licenceNumber;
    String? licenceFile;
    int? vehicleCount;
    List<VehicleFormState>? vehicleForms;

    switch (role) {
      case UserRole.customer:
        // No extra data
        break;
      case UserRole.driver:
        licenceNumber = _licenceNoController.text;
        licenceFile = ref.read(_licenceFileProvider);
        if (licenceFile == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please upload your licence file.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        break;
      case UserRole.owner:
        vehicleCount = int.tryParse(_vehicleCountController.text) ?? 0;
        vehicleForms = ref.read(vehicleFormsProvider);
        // You could add validation here to ensure all vehicle forms are filled
        break;
    }

    // Call the signup method on the AuthNotifier
    await ref
        .read(authProvider.notifier)
        .signUp(
          role: role,
          name: name,
          email: email,
          mobile: mobile,
          password: password,
          licenceNumber: licenceNumber,
          licenceFile: licenceFile,
          vehicleCount: vehicleCount,
          vehicleForms: vehicleForms,
        );
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(selectedRoleProvider);
    final authState = ref.watch(authProvider);
    final isLoading = authState is AuthStateLoading;

    // Listen for errors
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next is AuthStateError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      // Use a ResponsiveLayout to center the form on larger screens
      body: ResponsiveLayout(
        mobileBody: _buildForm(context, role, isLoading),
        tabletBody: _buildCenteredForm(context, role, isLoading, 600),
        webBody: _buildCenteredForm(context, role, isLoading, 700),
      ),
    );
  }

  Widget _buildCenteredForm(
    BuildContext context,
    UserRole? role,
    bool isLoading,
    double maxWidth,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Card(
          margin: const EdgeInsets.all(AppConstants.defaultPadding * 2),
          child: _buildForm(context, role, isLoading),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, UserRole? role, bool isLoading) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding * 1.5),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- 1. Role Selection ---
              Text('I am a...', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppConstants.formSpacing / 2),
              // Use SegmentedButton for a modern role switcher
              SegmentedButton<UserRole>(
                segments: const [
                  ButtonSegment(
                    value: UserRole.customer,
                    label: Text('Customer'),
                    icon: Icon(Icons.shopping_bag_outlined),
                  ),
                  ButtonSegment(
                    value: UserRole.owner,
                    label: Text('Vehicle Owner'),
                    icon: Icon(Icons.local_shipping_outlined),
                  ),
                  ButtonSegment(
                    value: UserRole.driver,
                    label: Text('Driver'),
                    icon: Icon(Icons.person_outline),
                  ),
                ],
                selected: {role!}, // Should not be null due to default
                onSelectionChanged: (newSelection) {
                  ref.read(selectedRoleProvider.notifier).state =
                      newSelection.first;
                },
              ),
              const SizedBox(height: AppConstants.formSpacing * 1.5),

              // --- 2. Common Fields ---
              CustomTextFormField(
                controller: _nameController,
                labelText: 'Full Name',
                validator: Validators.name,
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: AppConstants.formSpacing),
              CustomTextFormField(
                controller: _emailController,
                labelText: 'Email',
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
              ),
              const SizedBox(height: AppConstants.formSpacing),
              CustomTextFormField(
                controller: _mobileController,
                labelText: 'Mobile Number',
                validator: Validators.mobile,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
              ),
              const SizedBox(height: AppConstants.formSpacing),
              CustomTextFormField(
                controller: _passwordController,
                labelText: 'Password',
                validator: Validators.password,
                obscureText: true,
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: AppConstants.formSpacing),
              const Divider(),
              const SizedBox(height: AppConstants.formSpacing),

              // --- 3. Role-Specific Fields ---
              // Use AnimatedSize for a smooth transition when changing roles
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _buildRoleSpecificFields(context, role),
              ),

              const SizedBox(height: AppConstants.formSpacing * 2),

              // --- 4. Submit Button ---
              ElevatedButton(
                onPressed: isLoading ? null : _submitSignup,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Text('Create Account'),
              ),
              const SizedBox(height: AppConstants.formSpacing),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account?"),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/login');
                    },
                    child: const Text('Login'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the dynamic part of the form based on the selected role.
  Widget _buildRoleSpecificFields(BuildContext context, UserRole? role) {
    switch (role) {
      case UserRole.customer:
        // No extra fields for customer
        return Text(
          'You are signing up as a Customer. You will be able to find and book trucks.',
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        );
      case UserRole.driver:
        return _buildDriverFields(context);
      case UserRole.owner:
        return _buildOwnerFields(context);
      default:
        return Container();
    }
  }

  /// Fields for [UserRole.driver]
  Widget _buildDriverFields(BuildContext context) {
    final licenceFile = ref.watch(_licenceFileProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Driver Details', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppConstants.formSpacing),
        CustomTextFormField(
          controller: _licenceNoController,
          labelText: 'Driving Licence Number',
          validator: (val) => Validators.notEmpty(val, 'Licence Number'),
          prefixIcon: Icons.badge_outlined,
        ),
        const SizedBox(height: AppConstants.formSpacing),
        // File Upload Stub
        OutlinedButton.icon(
          icon: Icon(
            licenceFile == null
                ? Icons.upload_file_outlined
                : Icons.check_circle_outline,
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            foregroundColor: licenceFile == null
                ? Theme.of(context).colorScheme.onSurface
                : Colors.green,
          ),
          onPressed: () {
            // --- FILE PICKER LOGIC ---
            // In a real app, you'd use image_picker or file_picker.
            // FilePickerResult? result = await FilePicker.platform.pickFiles(
            //   type: FileType.custom,
            //   allowedExtensions: ['jpg', 'png', 'pdf'],
            // );
            // if (result != null) {
            //   ref.read(_licenceFileProvider.notifier).state = result.files.single;
            // }
            ref.read(_licenceFileProvider.notifier).state = 'licence_file.pdf';
          },
          label: Text(licenceFile ?? 'Upload Licence Image/PDF'),
        ),
      ],
    );
  }

  /// Fields for [UserRole.owner]
  Widget _buildOwnerFields(BuildContext context) {
    final vehicleForms = ref.watch(vehicleFormsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Owner Details', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppConstants.formSpacing),
        CustomTextFormField(
          controller: _vehicleCountController,
          labelText: 'Number of Vehicles',
          validator: (val) => Validators.isNumber(val, 'Vehicle Count'),
          keyboardType: TextInputType.number,
          prefixIcon: Icons.numbers_outlined,
        ),
        const SizedBox(height: AppConstants.formSpacing),
        // This ListView builds the dynamic vehicle forms
        if (vehicleForms.isNotEmpty)
          Text(
            'Vehicle Details',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ListView.builder(
          itemCount: vehicleForms.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            // Pass the state object for this specific form to the widget
            final formState = vehicleForms[index];
            return VehicleSubForm(
              key: ValueKey(index), // Important for stateful widgets in a list
              formState: formState,
            );
          },
        ),
      ],
    );
  }
}
