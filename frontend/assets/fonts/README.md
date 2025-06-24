# Font Files Required

This directory needs the following font files to be downloaded:

## Bungee Font
- **File**: `Bungee-Regular.ttf`
- **Download from**: https://fonts.google.com/specimen/Bungee
- **License**: Open Font License

## Inter Font
- **Files**: 
  - `Inter-Regular.ttf`
  - `Inter-Bold.ttf`
- **Download from**: https://fonts.google.com/specimen/Inter
- **License**: Open Font License

## Download Instructions

1. Visit the Google Fonts links above
2. Click "Download family"
3. Extract the ZIP file
4. Copy the required `.ttf` files to this directory

## Alternative Download Commands

If you have curl or wget available:

```bash
# Bungee
curl -o Bungee-Regular.ttf "https://github.com/google/fonts/raw/main/ofl/bungee/Bungee-Regular.ttf"

# Inter
curl -o Inter-Regular.ttf "https://github.com/google/fonts/raw/main/ofl/inter/Inter-Regular.ttf"
curl -o Inter-Bold.ttf "https://github.com/google/fonts/raw/main/ofl/inter/Inter-Bold.ttf"
```

## Note
The app will fall back to system fonts if these files are not present, but the custom theme styling may not display correctly. 