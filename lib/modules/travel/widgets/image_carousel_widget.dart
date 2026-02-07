import 'package:flutter/material.dart';

/// Image Carousel Widget - Display multiple images with swipe navigation
class ImageCarouselWidget extends StatefulWidget {
  final List<String> imageUrls;
  final String? imageUrl; // Fallback single image URL
  final String fallbackAssetImage;
  final double height;

  const ImageCarouselWidget({
    Key? key,
    required this.imageUrls,
    this.imageUrl,
    required this.fallbackAssetImage,
    this.height = 300,
  }) : super(key: key);

  @override
  State<ImageCarouselWidget> createState() => _ImageCarouselWidgetState();
}

class _ImageCarouselWidgetState extends State<ImageCarouselWidget> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Determine which images to display
  /// Priority: imageUrls > imageUrl > fallback to asset
  List<String> getImagesToDisplay() {
    // First check imageUrls
    if (widget.imageUrls.isNotEmpty) {
      return widget.imageUrls;
    }
    // Fallback to single imageUrl if available
    if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      return [widget.imageUrl!];
    }
    // Otherwise return empty to use asset fallback
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final imagesToDisplay = getImagesToDisplay();

    if (imagesToDisplay.isEmpty) {
      // Fallback to asset image
      return Container(
        width: double.infinity,
        height: widget.height,
        color: Colors.grey[300],
        child: Image.asset(
          widget.fallbackAssetImage,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                size: 48,
                color: Colors.grey[500],
              ),
            );
          },
        ),
      );
    }

    // Multiple images - show carousel with dots
    if (imagesToDisplay.length > 1) {
      return Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: imagesToDisplay.length,
            itemBuilder: (context, index) {
              return _buildImagePage(imagesToDisplay[index]);
            },
          ),
          // Dots indicator at bottom
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                imagesToDisplay.length,
                (index) => GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index ? 12 : 8,
                    height: _currentIndex == index ? 12 : 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 2,
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Single image
    return _buildImagePage(imagesToDisplay.first);
  }

  /// Build individual image page
  Widget _buildImagePage(String imageUrl) {
    return Container(
      width: double.infinity,
      height: widget.height,
      color: Colors.grey[300],
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          // Fallback to asset image on network error
          return Image.asset(
            widget.fallbackAssetImage,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 48,
                  color: Colors.grey[500],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
