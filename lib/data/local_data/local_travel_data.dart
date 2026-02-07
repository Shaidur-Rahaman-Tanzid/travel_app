import 'package:travel_app/data/models/travel_model.dart';

/// Local travel data repository - Contains sample travel destinations.
/// This simulates a database or JSON file for offline access.
class LocalTravelData {
  /// Get all travel destinations (can be loaded from JSON in assets for larger datasets).
  static List<TravelModel> getTravelDestinations() {
    return [
      TravelModel(
        id: '1',
        name: 'Eiffel Tower',
        country: 'France',
        description: 'Iconic iron lattice tower in Paris',
        longDescription:
            'The Eiffel Tower is an iron lattice tower located on the Champ de Mars in Paris, France. It is named after the engineer Gustave Eiffel. Built in 1889, it has become a global icon of France. The tower is 330 meters tall and attracts millions of visitors annually.',
        image: 'assets/images/eiffel_tower.jpg',
        imageUrl: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=600&h=400&fit=crop',
        rating: 4.8,
        reviews: 5243,
        bestTimeToVisit: 'September - October',
        attractions: [
          'Climb to summit',
          'Museum',
          'Night illuminations',
          'Restaurants'
        ],
        duration: '2-3 hours',
        category: 'Historical',
        budget: 'Medium',
        latitude: 48.8584,
        longitude: 2.2945,
      ),
      TravelModel(
        id: '2',
        name: 'Great Wall of China',
        country: 'China',
        description: 'Ancient fortification structure spanning vast distances',
        longDescription:
            'The Great Wall of China is one of the most impressive architectural feats in human history. Built over many centuries, it stretches over 21,000 kilometers. The wall was built to protect against invasions and control trade routes. Today, it stands as a symbol of Chinese civilization.',
        image: 'assets/images/great_wall.jpg',
        imageUrl: 'https://images.unsplash.com/photo-1508804185872-d7badad00f7d?w=600&h=400&fit=crop',
        rating: 4.7,
        reviews: 4856,
        bestTimeToVisit: 'April - May, September - October',
        attractions: [
          'Hiking',
          'Photography',
          'Ancient fortifications',
          'Museum'
        ],
        duration: '4-6 hours',
        category: 'Mountain',
        budget: 'Low',
        latitude: 40.4319,
        longitude: 115.8581,
      ),
      TravelModel(
        id: '3',
        name: 'Statue of Liberty',
        country: 'USA',
        description: 'Colossal neoclassical sculpture in New York Harbor',
        longDescription:
            'The Statue of Liberty is a colossal neoclassical sculpture located on Liberty Island in New York Harbor. A gift from France to the United States, it has become an iconic symbol of freedom and democracy. Built in 1886, it stands 93 meters tall and welcomes millions of visitors each year.',
        image: 'assets/images/statue_of_liberty.jpg',
        imageUrl: 'https://images.unsplash.com/photo-1479525304408-254e01b57783?w=600&h=400&fit=crop',
        rating: 4.6,
        reviews: 6125,
        bestTimeToVisit: 'April - June, September - October',
        attractions: [
          'Pedestal climb',
          'Crown access',
          'Museum',
          'Harbor views'
        ],
        duration: '3-4 hours',
        category: 'City',
        budget: 'Medium',
        latitude: 40.6892,
        longitude: -74.0445,
      ),
      TravelModel(
        id: '4',
        name: 'Taj Mahal',
        country: 'India',
        description: 'Ivory-white marble mausoleum of exceptional beauty',
        longDescription:
            'The Taj Mahal is an ivory-white marble mausoleum located on the right bank of the Yamuna River in Agra, India. Built by Mughal Emperor Shah Jahan in memory of his favorite wife, it is considered one of the greatest works of Mughal architecture and one of the most beautiful buildings in the world.',
        image: 'assets/images/taj_mahal.jpg',
        imageUrl: 'https://images.unsplash.com/photo-1564507592333-c60657eea523?w=600&h=400&fit=crop',
        rating: 4.9,
        reviews: 7234,
        bestTimeToVisit: 'October - March',
        attractions: [
          'Mausoleum',
          'Gardens',
          'Mosque',
          'Museum'
        ],
        duration: '2-3 hours',
        category: 'Historical',
        budget: 'Low',
        latitude: 27.1751,
        longitude: 78.0421,
      ),
      TravelModel(
        id: '5',
        name: 'Big Ben',
        country: 'United Kingdom',
        description: 'Historic clock tower located at Palace of Westminster',
        longDescription:
            'Big Ben, officially known as the Elizabeth Tower, is the iconic clock tower located at the Palace of Westminster in London. Built in 1859, it is one of the most recognizable symbols of the United Kingdom. The tower stands 96 meters tall and features the famous Great Bell.',
        image: 'assets/images/big_ben.jpg',
        imageUrl: 'https://images.unsplash.com/photo-1513635269975-59663e0ac1ad?w=600&h=400&fit=crop',
        rating: 4.7,
        reviews: 5678,
        bestTimeToVisit: 'May - September',
        attractions: [
          'Tower tours',
          'Parliament tours',
          'River views',
          'Night photography'
        ],
        duration: '2 hours',
        category: 'City',
        budget: 'Medium',
        latitude: 51.4975,
        longitude: -0.1244,
      ),
      TravelModel(
        id: '6',
        name: 'Christ the Redeemer',
        country: 'Brazil',
        description: 'Monumental statue overlooking Rio de Janeiro',
        longDescription:
            'Christ the Redeemer is a monumental sandstone and soapstone statue located atop Corcovado Mountain in Rio de Janeiro, Brazil. Built in 1931, it stands 30 meters tall and depicts Jesus Christ with outstretched arms. It has become an iconic symbol of Rio and one of the most visited monuments in the world.',
        image: 'assets/images/christ_redeemer.jpg',
        imageUrl: 'https://images.unsplash.com/photo-1483729558449-99daa64bbb5d?w=600&h=400&fit=crop',
        rating: 4.8,
        reviews: 5890,
        bestTimeToVisit: 'December - March',
        attractions: [
          'Statue visit',
          'City views',
          'Forest trails',
          'Museum'
        ],
        duration: '3-4 hours',
        category: 'Mountain',
        budget: 'Medium',
        latitude: -22.9519,
        longitude: -43.2105,
      ),
    ];
  }

  /// Get all unique categories
  static List<String> getCategories() {
    return ['All', 'Historical', 'Mountain', 'City', 'Beach'];
  }

  /// Get all unique budgets
  static List<String> getBudgets() {
    return ['All', 'Low', 'Medium', 'High'];
  }
}
