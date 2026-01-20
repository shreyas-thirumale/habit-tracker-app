import 'package:flutter/material.dart';
import 'dart:ui';
import '../../services/profile_picture_service.dart';

class ProfilePictureSelector extends StatefulWidget {
  final String? selectedPicture;
  final double radius;
  final VoidCallback? onTap;
  final bool showEditIcon;
  final bool isLoading;

  const ProfilePictureSelector({
    super.key,
    this.selectedPicture,
    this.radius = 50,
    this.onTap,
    this.showEditIcon = true,
    this.isLoading = false,
  });

  @override
  State<ProfilePictureSelector> createState() => _ProfilePictureSelectorState();
}

class _ProfilePictureSelectorState extends State<ProfilePictureSelector> {
  String? _currentPicture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentPicture = widget.selectedPicture;
  }

  @override
  void didUpdateWidget(ProfilePictureSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedPicture != oldWidget.selectedPicture) {
      _currentPicture = widget.selectedPicture;
    }
  }

  Future<void> _showPictureSelectionDialog() async {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }

    final String? selectedPicture = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return ProfilePictureSelectionDialog(
          currentSelection: _currentPicture,
        );
      },
    );

    if (selectedPicture != null && selectedPicture != _currentPicture) {
      setState(() => _isLoading = true);
      
      try {
        await ProfilePictureService.updateSelectedProfilePicture(selectedPicture);
        
        setState(() {
          _currentPicture = selectedPicture;
          _isLoading = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile picture updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update profile picture: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showPictureSelectionDialog,
      child: Stack(
        children: [
          CircleAvatar(
            radius: widget.radius,
            backgroundColor: Colors.white,
            backgroundImage: _currentPicture != null
                ? AssetImage(ProfilePictureService.getAssetPath(_currentPicture!))
                : null,
            child: _currentPicture == null
                ? Icon(
                    Icons.person,
                    size: widget.radius,
                    color: Colors.white,
                  )
                : null,
          ),
          if (widget.showEditIcon || widget.isLoading || _isLoading)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: widget.isLoading || _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(
                          Icons.edit,
                          size: 16,
                          color: Colors.white,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProfilePictureSelectionDialog extends StatelessWidget {
  final String? currentSelection;

  const ProfilePictureSelectionDialog({
    super.key,
    this.currentSelection,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Profile Picture',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 280,
                  child: GridView.builder(
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    itemCount: ProfilePictureService.availablePictures.length,
                    itemBuilder: (context, index) {
                      final pictureName = ProfilePictureService.availablePictures[index];
                      final isSelected = currentSelection == pictureName;
                      
                      return GestureDetector(
                        onTap: () => Navigator.of(context).pop(pictureName),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                  ? const Color(0xFF2196F3)
                                  : Colors.white.withOpacity(0.3),
                              width: isSelected ? 3 : 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Image.asset(
                              ProfilePictureService.getAssetPath(pictureName),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.white.withOpacity(0.1),
                                  child: const Icon(
                                    Icons.error,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white70,
                      ),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
