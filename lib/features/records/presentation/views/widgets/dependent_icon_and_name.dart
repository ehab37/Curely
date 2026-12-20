import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/widgets/image_input/profile_cached_image_widget.dart';
import 'package:flutter/material.dart';

class DependentIconAndName extends StatelessWidget {
  const DependentIconAndName({
    super.key,
    required this.isActive,
    required this.dependentName,
    this.isAddButton = false,
    this.dependentImage,
  });

  final bool isActive;
  final String dependentName;
  final bool isAddButton;
  final String? dependentImage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Column(
        children: [
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            height: 60,
            width: 60,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              shape: BoxShape.circle,
              border: isActive
                  ? Border.all(color: Theme.of(context).primaryColor, width: 4)
                  : null,
            ),
            child: Container(
              alignment: AlignmentDirectional.center,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
                border: isActive
                    ? Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 1,
                      )
                    : null,
              ),
              child: isAddButton
                  ? Icon(Icons.add)
                  : dependentImage != null
                  ? ProfileCachedImageWidget(
                      imageUrl: dependentImage,
                      isProfile: false,
                    )
                  : Text(
                      dependentName[0].toUpperCase(),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
            ),
          ),
          2.verticalSpacing,
          Text(dependentName, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
