import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/app_scope.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../models/enums.dart';

/// Second onboarding screen: collects the young person's basic profile.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _countryController = TextEditingController();
  EducationLevel? _educationLevel;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final age = int.tryParse(_ageController.text.trim());
    final controller = AppScope.of(context);
    await controller.updateProfile(
      firstName: _nameController.text,
      age: age,
      country: _countryController.text.trim().isEmpty
          ? null
          : _countryController.text.trim(),
      educationLevel: _educationLevel,
    );
    if (mounted) widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.screenPaddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppConstants.spacingXL),
            Text(
              AppStrings.onboardingProfileTitle,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              AppStrings.onboardingProfileSubtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppConstants.spacingXL),
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _nameController,
                        label: AppStrings.firstNameLabel,
                        hint: AppStrings.firstNameHint,
                        prefixIcon: Icons.person_outline,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) return AppStrings.firstNameRequired;
                          if (v.length > 40) return AppStrings.firstNameTooLong;
                          return null;
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingL),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: AppTextField(
                              controller: _ageController,
                              label: AppStrings.ageLabel,
                              hint: AppStrings.ageHint,
                              prefixIcon: Icons.cake_outlined,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final v = value?.trim() ?? '';
                                if (v.isEmpty) return null;
                                final age = int.tryParse(v);
                                if (age == null || age < 5 || age > 100) {
                                  return 'Enter a valid age';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacingL),
                          Expanded(
                            flex: 3,
                            child: AppTextField(
                              controller: _countryController,
                              label: AppStrings.countryLabel,
                              hint: AppStrings.countryHint,
                              prefixIcon: Icons.public_outlined,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingL),
                      DropdownButtonFormField<EducationLevel>(
                        initialValue: _educationLevel,
                        decoration: InputDecoration(
                          labelText: AppStrings.educationLevelLabel,
                          prefixIcon: const Icon(Icons.school_outlined),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 52),
                        ),
                        items: EducationLevel.values
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e.label),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _educationLevel = value),
                      ),
                      const SizedBox(height: AppConstants.spacingXXL),
                    ],
                  ),
                ),
              ),
            ),
            AppButton(
              label: AppStrings.next,
              icon: Icons.arrow_forward,
              onPressed: _submit,
            ),
            const SizedBox(height: AppConstants.spacingL),
          ],
        ),
      ),
    );
  }
}