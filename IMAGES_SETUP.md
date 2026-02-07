# 🖼️ Adding Travel Destination Images

## Overview
The Travel App is pre-configured to display images for each travel destination. If images are not provided, the app will display a gray placeholder with an error icon.

## Image Files Required

Place the following image files in the `assets/images/` directory:

| Filename | Destination | Resolution (Recommended) |
|----------|-------------|-------------------------|
| `eiffel_tower.jpg` | Eiffel Tower, France | 1080x1080 or larger |
| `great_wall.jpg` | Great Wall of China, China | 1080x1080 or larger |
| `statue_of_liberty.jpg` | Statue of Liberty, USA | 1080x1080 or larger |
| `taj_mahal.jpg` | Taj Mahal, India | 1080x1080 or larger |
| `big_ben.jpg` | Big Ben, United Kingdom | 1080x1080 or larger |
| `christ_redeemer.jpg` | Christ the Redeemer, Brazil | 1080x1080 or larger |

## Free Image Resources

### Recommended Services
1. **Unsplash** - https://unsplash.com
   - High-quality, free images
   - No attribution required
   - Search: "eiffel tower", "great wall china", etc.

2. **Pexels** - https://pexels.com
   - Free stock photos
   - Good resolution
   - Easy download

3. **Pixabay** - https://pixabay.com
   - Large collection
   - Multiple formats
   - No copyright issues

## Steps to Add Images

### Method 1: Download from Web (Recommended)

1. Visit Unsplash.com or Pexels.com
2. Search for each destination
3. Download high-resolution images
4. Rename files according to the table above
5. Place in `assets/images/` folder
6. Run `flutter pub get` to update assets
7. Test the app

### Method 2: Use Command Line

```bash
# Example: Download using curl (if available)
curl -o assets/images/eiffel_tower.jpg [image_url]

# Then run
flutter pub get
flutter run
```

### Method 3: Using External Apps

1. Use photo editors (Photoshop, Figma, etc.)
2. Create custom images for each destination
3. Export as JPG or PNG
4. Follow steps above

## Image Specifications

### Format
- **Preferred**: JPG (good compression, supported everywhere)
- **Alternative**: PNG (lossless, larger file size)

### Dimensions
- **Minimum**: 800x800 pixels
- **Recommended**: 1080x1080 or 1200x900 pixels
- **Maximum**: Keep under 2MB per image for good performance

### Aspect Ratio
- **Recommended**: Square (1:1) or 4:3 for best fit
- The app will handle different ratios with `BoxFit.cover`

## Optimization Tips

### Compress Images
Before adding to the app, compress images:

**Online Tools:**
- TinyPNG: https://tinypng.com/
- ImageOptim: https://imageoptim.com/
- Kraken.io: https://kraken.io/

**Command Line (ImageMagick):**
```bash
convert input.jpg -quality 85 -resize 1080x1080 output.jpg
```

### File Size Targets
- Target: 200-400 KB per image
- Total assets folder: < 3 MB

## Troubleshooting

### Images Not Showing

**Problem**: App shows gray placeholder with error icon

**Solution**:
1. Verify file names match exactly (case-sensitive on Linux/Mac)
2. Check `pubspec.yaml` has `assets:` section:
   ```yaml
   flutter:
     assets:
       - assets/images/
   ```
3. Run `flutter pub get` and restart app
4. Verify file paths are correct

### Images Look Pixelated

**Problem**: Images appear blurry or pixelated

**Solution**:
- Download higher resolution images
- Minimum 1080x1080 pixels recommended
- Check original source quality

### App Performance Issues

**Problem**: App is slow or laggy after adding images

**Solution**:
- Compress images (aim for < 300 KB each)
- Use online compression tools
- Remove unnecessary images
- Use JPG instead of PNG

## Auto-Placeholder Behavior

If an image file is missing:
- Gray container is displayed
- An error icon is shown
- App continues to function normally
- No crashes or warnings

You can still:
- Navigate between screens
- View all information except the image
- Add images later without code changes

## Adding More Destinations

To add a new destination with image:

1. **Update Travel Model** in `lib/data/local_data/local_travel_data.dart`:
   ```dart
   TravelModel(
     id: 7,
     name: 'New Destination',
     image: 'assets/images/new_destination.jpg',
     // ... other fields
   ),
   ```

2. **Add image file**: Place `new_destination.jpg` in `assets/images/`

3. **Update pubspec.yaml** if adding new asset paths:
   ```yaml
   assets:
     - assets/images/
   ```

4. **Run app**: `flutter pub get && flutter run`

## Best Practices

✅ **Do**
- Use consistent image naming (snake_case)
- Optimize images before adding
- Test on different devices
- Keep images organized in one folder
- Use high-quality source images

❌ **Don't**
- Use copyrighted images without permission
- Add unoptimized large images (>1 MB each)
- Mix image formats in same folder
- Use very small images (< 400x400)
- Ignore placeholder feedback

## Legal & Copyright

### Using Copyrighted Images
Always ensure you have the right to use images:

- ✅ Images from Unsplash, Pexels, Pixabay (free)
- ✅ Creative Commons Licensed images (with proper attribution)
- ✅ Your own photos
- ❌ Copyright-protected images without permission
- ❌ Screenshots from other apps/websites

### Attribution
If using Creative Commons images, include attribution:
```
Photo by [Author Name] on [Source Name]
```

You can add this information in the long description of the destination.

---

**Need Help?** Check DEVELOPER_GUIDE.md for more information.
