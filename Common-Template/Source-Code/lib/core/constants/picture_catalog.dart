import 'package:flutter/material.dart';

/// Definition for each offline vector picture card option.
class PictureOption {
  const PictureOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.defaultColor,
  });

  final String id;
  final String label;
  final IconData icon;
  final String defaultColor;
}

class PictureCatalog {
  PictureCatalog._();

  static const List<PictureOption> items = [
    PictureOption(id: 'wake', label: 'Wake Up', icon: Icons.wb_sunny_rounded, defaultColor: 'honey'),
    PictureOption(id: 'hands', label: 'Wash Hands', icon: Icons.clean_hands_rounded, defaultColor: 'sky'),
    PictureOption(id: 'teeth', label: 'Brush Teeth', icon: Icons.sentiment_satisfied_alt_rounded, defaultColor: 'teal'),
    PictureOption(id: 'clothes', label: 'Get Dressed', icon: Icons.checkroom_rounded, defaultColor: 'lavender'),
    PictureOption(id: 'breakfast', label: 'Breakfast', icon: Icons.breakfast_dining_rounded, defaultColor: 'peach'),
    PictureOption(id: 'backpack', label: 'Backpack', icon: Icons.backpack_rounded, defaultColor: 'sage'),
    PictureOption(id: 'sensory', label: 'Quiet Break', icon: Icons.headphones_rounded, defaultColor: 'lavender'),
    PictureOption(id: 'snack', label: 'Snack', icon: Icons.apple_rounded, defaultColor: 'peach'),
    PictureOption(id: 'study', label: 'Learning', icon: Icons.menu_book_rounded, defaultColor: 'sky'),
    PictureOption(id: 'play', label: 'Play Time', icon: Icons.sports_soccer_rounded, defaultColor: 'sage'),
    PictureOption(id: 'tidy', label: 'Tidy Up', icon: Icons.inventory_2_rounded, defaultColor: 'honey'),
    PictureOption(id: 'screenoff', label: 'Screen Rest', icon: Icons.bedtime_rounded, defaultColor: 'peach'),
    PictureOption(id: 'bath', label: 'Bath Time', icon: Icons.bathtub_rounded, defaultColor: 'sky'),
    PictureOption(id: 'pajamas', label: 'Pajamas', icon: Icons.nightlight_round, defaultColor: 'lavender'),
    PictureOption(id: 'book', label: 'Story Book', icon: Icons.auto_stories_rounded, defaultColor: 'honey'),
    PictureOption(id: 'sleep', label: 'Sleep', icon: Icons.hotel_rounded, defaultColor: 'lavender'),
    PictureOption(id: 'water', label: 'Drink Water', icon: Icons.water_drop_rounded, defaultColor: 'sky'),
    PictureOption(id: 'music', label: 'Music', icon: Icons.music_note_rounded, defaultColor: 'lavender'),
    PictureOption(id: 'shoes', label: 'Shoes On', icon: Icons.directions_walk_rounded, defaultColor: 'teal'),
    PictureOption(id: 'hug', label: 'Hug & Calm', icon: Icons.favorite_rounded, defaultColor: 'peach'),
    PictureOption(id: 'car', label: 'Car Ride', icon: Icons.directions_car_rounded, defaultColor: 'peach'),
    PictureOption(id: 'art', label: 'Art & Draw', icon: Icons.palette_rounded, defaultColor: 'honey'),
    PictureOption(id: 'medicine', label: 'Vitamins', icon: Icons.medication_rounded, defaultColor: 'sage'),
    PictureOption(id: 'star', label: 'Special Task', icon: Icons.star_rounded, defaultColor: 'honey'),
  ];

  static PictureOption byId(String id) {
    return items.firstWhere(
      (item) => item.id == id,
      orElse: () => items.first,
    );
  }

  static IconData routineIcon(String iconKey) {
    switch (iconKey) {
      case 'sun':
        return Icons.wb_sunny_rounded;
      case 'afternoon':
        return Icons.wb_cloudy_rounded;
      case 'moon':
        return Icons.nights_stay_rounded;
      default:
        return Icons.auto_awesome_rounded;
    }
  }
}
