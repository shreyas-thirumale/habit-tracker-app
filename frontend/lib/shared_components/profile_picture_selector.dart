import 'package:flutter/material.dart';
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
            backgroundColor: Colors.grey[200],
            backgroundImage: _currentPicture != null
                ? AssetImage(ProfilePictureService.getAssetPath(_currentPicture!))
                : null,
            child: _currentPicture == null
                ? Icon(
                    Icons.person,
                    size: widget.radius,
                    color: Colors.grey[600],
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
    return AlertDialog(
      title: const Text(
        'Select Profile Picture',
        style: TextStyle(fontSize: 18),
      ),
      content: SizedBox(
        width: 280, // Fixed width to make it smaller
        height: 200, // Fixed height to make it more compact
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
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.primary 
                        : Colors.grey[300]!,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Image.asset(
                    ProfilePictureService.getAssetPath(pictureName),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.error,
                          color: Colors.grey,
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
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
