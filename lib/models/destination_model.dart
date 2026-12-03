import 'package:flutter/material.dart';

class EventSpace {
  final String name;
  final String description;
  final String capacity;
  final IconData icon;

  EventSpace({
    required this.name,
    required this.description,
    required this.capacity,
    required this.icon,
  });

  factory EventSpace.fromJson(Map<String, dynamic> json) {
    return EventSpace(
      name: json['name'] ?? json['title'] ?? '',
      description: json['description'] ?? json['desc'] ?? '',
      capacity: json['capacity'] ?? '200 - 500 Guests',
      icon: _parseIcon(json['icon'] ?? json['icon_name']),
    );
  }

  static IconData _parseIcon(dynamic iconVal) {
    if (iconVal is IconData) return iconVal;
    final str = iconVal?.toString().toLowerCase() ?? '';
    if (str.contains('pool') || str.contains('swimming')) return Icons.pool;
    if (str.contains('deck') || str.contains('patio')) return Icons.deck;
    if (str.contains('castle') ||
        str.contains('fort') ||
        str.contains('palace')) {
      return Icons.castle;
    }
    if (str.contains('park') ||
        str.contains('lawn') ||
        str.contains('garden')) {
      return Icons.park;
    }
    if (str.contains('beach') || str.contains('sea') || str.contains('ocean')) {
      return Icons.beach_access;
    }
    if (str.contains('mountain') ||
        str.contains('landscape') ||
        str.contains('hill')) {
      return Icons.landscape;
    }
    if (str.contains('water') ||
        str.contains('river') ||
        str.contains('lake')) {
      return Icons.water;
    }
    return Icons.meeting_room;
  }
}

class DestinationPackage {
  final int id;
  final String packageName;
  final double price;
  final String duration;
  final List<String> inclusions;
  final String? imageUrl;

  DestinationPackage({
    required this.id,
    required this.packageName,
    required this.price,
    required this.duration,
    required this.inclusions,
    this.imageUrl,
  });

  factory DestinationPackage.fromJson(Map<String, dynamic> json) {
    return DestinationPackage(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      packageName: json['package_name'] ?? '',
      price: (json['price'] != null)
          ? double.parse(json['price'].toString())
          : 0.0,
      duration: json['duration'] ?? '3 Days / 2 Nights',
      inclusions: json['inclusions'] != null
          ? List<String>.from(json['inclusions'])
          : [],
      imageUrl: json['image_url'],
    );
  }
}

class DestinationVenue {
  final int id;
  final String name;
  final String
      category; // '5-Star Resort', 'Royal Palace Venue', 'Heritage Hotel'
  final String location;
  final double rating;
  final int totalReviews;
  final double startingPrice;
  final String imageUrl;
  final List<String>? galleryImages;
  final String description;
  final List<String> amenities;
  final List<EventSpace>? eventSpaces;
  final String? timings;

  DestinationVenue({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.rating,
    required this.totalReviews,
    required this.startingPrice,
    required this.imageUrl,
    this.galleryImages,
    required this.description,
    required this.amenities,
    this.eventSpaces,
    this.timings,
  });

  factory DestinationVenue.fromJson(Map<String, dynamic> json) {
    return DestinationVenue(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      category: json['category'] ?? 'Resort',
      location: json['location'] ?? '',
      rating: (json['rating'] != null)
          ? double.parse(json['rating'].toString())
          : 4.8,
      totalReviews: json['total_reviews'] != null
          ? int.parse(json['total_reviews'].toString())
          : 25,
      startingPrice: (json['starting_price'] != null)
          ? double.parse(json['starting_price'].toString())
          : 50000.0,
      imageUrl: json['image_url'] ?? '',
      galleryImages: json['gallery_images'] != null
          ? List<String>.from(json['gallery_images'])
          : null,
      description: json['description'] ?? '',
      amenities:
          json['amenities'] != null ? List<String>.from(json['amenities']) : [],
      eventSpaces: json['event_spaces'] != null && json['event_spaces'] is List
          ? (json['event_spaces'] as List)
              .map((e) => EventSpace.fromJson(e))
              .toList()
          : null,
      timings: json['timings'],
    );
  }

  String getOperatingHours() {
    if (timings != null && timings!.isNotEmpty) return timings!;
    final nameLower = name.toLowerCase();
    if (nameLower.contains('laxmi vilas') || nameLower.contains('palace')) {
      return 'Palace Sightseeing Tour: 9:30 AM - 5:00 PM (Closed Mondays)\nWedding Event Slots: Day (9:00 AM - 3:00 PM) | Evening (6:00 PM - 1:00 AM)';
    } else if (nameLower.contains('statue of unity') ||
        nameLower.contains('kevadia')) {
      return 'Statue Monument Hours: 8:00 AM - 6:00 PM (Closed Mondays)\nResort Check-in: 12:00 PM | Check-out: 10:00 AM';
    } else if (nameLower.contains('rann') || nameLower.contains('kutch')) {
      return 'White Desert Visit: 6:00 AM - 8:00 PM (Full Moon Recommended)\nLuxury Tent Check-in: 12:30 PM | Check-out: 9:30 AM';
    }
    return 'Resort Check-in: 2:00 PM | Check-out: 11:00 AM\nEvent Banquets: Available 24 Hours on Prior Booking';
  }

  List<String> getGalleryImages() {
    if (galleryImages != null && galleryImages!.isNotEmpty) {
      return galleryImages!;
    }

    final String catLower = category.toLowerCase();
    final String nameLower = name.toLowerCase();
    final String locLower = location.toLowerCase();

    // 1. Beach & Island Resorts (Goa, Diu, Oceanfront)
    if (catLower.contains('beach') ||
        locLower.contains('goa') ||
        locLower.contains('diu') ||
        nameLower.contains('beach')) {
      return [
        imageUrl,
        'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=1000', // Ocean Sunset Altar
        'https://images.unsplash.com/photo-1540541338287-41700207dee6?w=1000', // Poolside Villa
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1000', // Beachfront Cocktail Lawn
        'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=1000', // Tropical Spa & Lagoon
      ];
    }

    // 2. Heritage Palaces & Forts (Jaipur, Jodhpur, Udaipur, Vadodara)
    if (catLower.contains('palace') ||
        catLower.contains('fort') ||
        catLower.contains('heritage') ||
        locLower.contains('jaipur') ||
        locLower.contains('jodhpur') ||
        locLower.contains('udaipur')) {
      return [
        imageUrl,
        'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1000', // Royal Courtyard Mandap
        'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=1000', // Mughal Garden Lawn
        'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=1000', // Chandelier Darbar Ballroom
        'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=1000', // Sheesh Mahal Suite
      ];
    }

    // 3. Backwaters & Lake Resorts (Kerala, Kumarakom, Alleppey)
    if (catLower.contains('lake') ||
        catLower.contains('backwater') ||
        locLower.contains('kerala') ||
        locLower.contains('alleppey') ||
        locLower.contains('kumarakom')) {
      return [
        imageUrl,
        'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=1000', // Houseboat Water Procession
        'https://images.unsplash.com/photo-1540541338287-41700207dee6?w=1000', // Lakefront Palm Lawn
        'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=1000', // Meandering Lagoon Villa
        'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=1000', // Sunset Lake Terrace Bar
      ];
    }

    // 4. Eco / Wilderness / Jungle Resorts (Gir Forest, Kutch Desert, Statue of Unity)
    return [
      imageUrl,
      'https://images.unsplash.com/photo-1547471080-7cc2caa01a7e?w=1000', // Nature Garden Stage
      'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=1000', // Starry Night Bonfire Mandap
      'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1000', // Glass Pavilion Altar
      'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=1000', // Luxury Tent Suite
    ];
  }

  List<EventSpace> getEventSpaces() {
    if (eventSpaces != null && eventSpaces!.isNotEmpty) {
      return eventSpaces!;
    }

    final String nameLower = name.toLowerCase();
    final String categoryLower = category.toLowerCase();
    final String locationLower = location.toLowerCase();

    // Deterministic hash based on venue.id and venue.name length to create varied capacities and space names
    final int hash = (id * 31 + name.length * 17) % 997;

    // Clean up short name for building natural titles (e.g. "Taj Lake", "Umaid Bhawan", "Narmada Tent")
    final String venueShortName = name
        .replaceAll(RegExp(r'^(The|A)\s+', caseSensitive: false), '')
        .split(' ')
        .take(2)
        .join(' ');

    List<EventSpace> list = [];

    // 1. Royal Palace / Fort / Heritage Venue
    if (categoryLower.contains('palace') ||
        categoryLower.contains('fort') ||
        categoryLower.contains('heritage') ||
        nameLower.contains('palace') ||
        nameLower.contains('fort') ||
        nameLower.contains('haveli') ||
        nameLower.contains('garh') ||
        nameLower.contains('mahal')) {
      final cap1Min = 500 + (hash % 6) * 50;
      final cap1Max = cap1Min + 450 + (hash % 5) * 100;
      final cap2Min = 300 + (hash % 4) * 50;
      final cap2Max = cap2Min + 250 + (hash % 4) * 80;
      final cap3Min = 200 + (hash % 3) * 50;
      final cap3Max = cap3Min + 200 + (hash % 3) * 50;
      final cap4Min = 150 + (hash % 3) * 30;
      final cap4Max = cap4Min + 120 + (hash % 4) * 40;

      list = [
        EventSpace(
          name: "$venueShortName Royal Mandap Lawn",
          description:
              "Outdoor Marwari Floral Mandap, Elephant Welcome & Baraat Stage",
          capacity: "$cap1Min - $cap1Max Guests",
          icon: Icons.castle,
        ),
        EventSpace(
          name: "Grand Imperial Chandelier Ballroom",
          description: "Indoor Air-Conditioned Royal Heritage Banquet",
          capacity: "$cap2Min - $cap2Max Guests",
          icon: Icons.meeting_room,
        ),
        EventSpace(
          name: "Rooftop Fort Rampart Terrace",
          description: "Sunset Cocktail Lounge, Folk Dance & Sangeet Stage",
          capacity: "$cap3Min - $cap3Max Guests",
          icon: Icons.deck,
        ),
        EventSpace(
          name: "Lotus Palace Courtyard",
          description:
              "Traditional Haldi, Mehendi & Intimate Pre-wedding Rituals",
          capacity: "$cap4Min - $cap4Max Guests",
          icon: Icons.pool,
        ),
      ];
    }
    // 2. Beach / Coastal / Ocean Resort
    else if (categoryLower.contains('beach') ||
        categoryLower.contains('ocean') ||
        categoryLower.contains('coastal') ||
        nameLower.contains('beach') ||
        nameLower.contains('ocean') ||
        nameLower.contains('sea') ||
        nameLower.contains('bay') ||
        nameLower.contains('cove') ||
        nameLower.contains('lagoon') ||
        locationLower.contains('goa') ||
        locationLower.contains('kovalam') ||
        locationLower.contains('kerala') ||
        locationLower.contains('andaman') ||
        locationLower.contains('pondicherry')) {
      final cap1Min = 400 + (hash % 5) * 50;
      final cap1Max = cap1Min + 400 + (hash % 6) * 90;
      final cap2Min = 250 + (hash % 4) * 50;
      final cap2Max = cap2Min + 250 + (hash % 4) * 80;
      final cap3Min = 180 + (hash % 3) * 40;
      final cap3Max = cap3Min + 200 + (hash % 4) * 50;
      final cap4Min = 100 + (hash % 4) * 25;
      final cap4Max = cap4Min + 140 + (hash % 3) * 35;

      list = [
        EventSpace(
          name: "$venueShortName Sunset Ocean Lawn",
          description: "Beachside Sand Mandap & Sunset Vows Exchange",
          capacity: "$cap1Min - $cap1Max Guests",
          icon: Icons.beach_access,
        ),
        EventSpace(
          name: "Grand Coastal Palms Ballroom",
          description: "Indoor AC Sea-view Banquet & Reception Hall",
          capacity: "$cap2Min - $cap2Max Guests",
          icon: Icons.meeting_room,
        ),
        EventSpace(
          name: "Poolside Sundowner Deck",
          description: "Tropical Cocktail, DJ Sangeet & Beach Sundowner",
          capacity: "$cap3Min - $cap3Max Guests",
          icon: Icons.pool,
        ),
        EventSpace(
          name: "Private Lagoon Garden Cove",
          description: "Haldi & Mehendi Sundowner Rituals by the Water",
          capacity: "$cap4Min - $cap4Max Guests",
          icon: Icons.water,
        ),
      ];
    }
    // 3. Hill Station / Mountain / Valley Resort
    else if (categoryLower.contains('hill') ||
        categoryLower.contains('mountain') ||
        categoryLower.contains('valley') ||
        categoryLower.contains('eco') ||
        nameLower.contains('hill') ||
        nameLower.contains('ridge') ||
        nameLower.contains('valley') ||
        nameLower.contains('pine') ||
        nameLower.contains('alpine') ||
        locationLower.contains('shimla') ||
        locationLower.contains('manali') ||
        locationLower.contains('mussoorie') ||
        locationLower.contains('nainital') ||
        locationLower.contains('coorg') ||
        locationLower.contains('munnar')) {
      final cap1Min = 300 + (hash % 4) * 50;
      final cap1Max = cap1Min + 300 + (hash % 5) * 80;
      final cap2Min = 200 + (hash % 4) * 40;
      final cap2Max = cap2Min + 220 + (hash % 4) * 70;
      final cap3Min = 120 + (hash % 3) * 30;
      final cap3Max = cap3Min + 160 + (hash % 3) * 40;

      list = [
        EventSpace(
          name: "$venueShortName Panoramic Ridge Meadow",
          description: "Open Mountain Peak Mandap & Valley View Ceremony",
          capacity: "$cap1Min - $cap1Max Guests",
          icon: Icons.landscape,
        ),
        EventSpace(
          name: "Pine Wood Glasshouse Pavilion",
          description: "Heated Indoor Glasshouse Banquet & Stage",
          capacity: "$cap2Min - $cap2Max Guests",
          icon: Icons.domain,
        ),
        EventSpace(
          name: "Sunset Bonfire Deck",
          description: "Acoustic Sangeet Night, High Tea & Bonfire Gala",
          capacity: "$cap3Min - $cap3Max Guests",
          icon: Icons.deck,
        ),
      ];
    }
    // 4. Desert / Tent City / Kutch / Jaisalmer Resort
    else if (categoryLower.contains('tent') ||
        categoryLower.contains('desert') ||
        nameLower.contains('tent') ||
        nameLower.contains('rann') ||
        nameLower.contains('desert') ||
        nameLower.contains('dunes') ||
        locationLower.contains('kutch') ||
        locationLower.contains('jaisalmer') ||
        locationLower.contains('kevadia') ||
        locationLower.contains('bikaner')) {
      final cap1Min = 450 + (hash % 5) * 50;
      final cap1Max = cap1Min + 400 + (hash % 6) * 90;
      final cap2Min = 280 + (hash % 4) * 40;
      final cap2Max = cap2Min + 270 + (hash % 4) * 70;
      final cap3Min = 160 + (hash % 3) * 30;
      final cap3Max = cap3Min + 190 + (hash % 4) * 40;

      list = [
        EventSpace(
          name: "$venueShortName Moonlit Desert Arena",
          description: "Open Sky Desert Mandap with Camel Carriage Entrance",
          capacity: "$cap1Min - $cap1Max Guests",
          icon: Icons.park,
        ),
        EventSpace(
          name: "Royal Marwari Tent Pavilion",
          description: "Luxury Tented Air-Conditioned Banquet & Dining Hall",
          capacity: "$cap2Min - $cap2Max Guests",
          icon: Icons.meeting_room,
        ),
        EventSpace(
          name: "Dune View Folk Sangeet Stage",
          description: "Cultural Folk Dance, Garba Night & Firework Gala",
          capacity: "$cap3Min - $cap3Max Guests",
          icon: Icons.deck,
        ),
      ];
    }
    // 5. General Luxury Hotel / Banquet / Resort
    else {
      final cap1Min = 400 + (hash % 6) * 50;
      final cap1Max = cap1Min + 450 + (hash % 5) * 90;
      final cap2Min = 250 + (hash % 4) * 50;
      final cap2Max = cap2Min + 270 + (hash % 4) * 80;
      final cap3Min = 150 + (hash % 3) * 30;
      final cap3Max = cap3Min + 180 + (hash % 4) * 50;

      list = [
        EventSpace(
          name: "$venueShortName Grand Emerald Lawn",
          description: "Sprawling Floral Mandap & Open Sky Wedding Reception",
          capacity: "$cap1Min - $cap1Max Guests",
          icon: Icons.deck,
        ),
        EventSpace(
          name: "Pillarless Crystal Ballroom",
          description: "Indoor Air-Conditioned Luxury Banquet & HD Stage",
          capacity: "$cap2Min - $cap2Max Guests",
          icon: Icons.meeting_room,
        ),
        EventSpace(
          name: "Poolside Sangeet & Cocktail Terrace",
          description: "Sunset Cocktail Party, DJ Sangeet & Sundowner",
          capacity: "$cap3Min - $cap3Max Guests",
          icon: Icons.pool,
        ),
      ];
    }

    return list;
  }
}

class DestinationModel {
  final int id;
  final String title;
  final String location;
  final String? imageUrl;
  final String? description;
  final double startingPrice;
  final bool isPopular;
  final List<DestinationPackage> packages;
  final List<DestinationVenue>? customVenues;

  DestinationModel({
    required this.id,
    required this.title,
    required this.location,
    this.imageUrl,
    this.description,
    required this.startingPrice,
    required this.isPopular,
    required this.packages,
    this.customVenues,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    List<DestinationPackage> pkgs = [];
    if (json['packages'] != null && json['packages'] is List) {
      pkgs = (json['packages'] as List)
          .map((p) => DestinationPackage.fromJson(p))
          .toList();
    }

    return DestinationModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      imageUrl: json['image_url'],
      description: json['description'],
      startingPrice: (json['starting_price'] != null)
          ? double.parse(json['starting_price'].toString())
          : 0.0,
      isPopular:
          json['is_popular'].toString() == '1' || json['is_popular'] == true,
      packages: pkgs,
    );
  }

  /// Returns tailored resorts, venues, and luxury hotels for this destination (22+ items per destination)
  List<DestinationVenue> getVenuesAndResorts() {
    if (customVenues != null && customVenues!.length >= 20) {
      return customVenues!;
    }

    final baseVenues = _getSpecificVenues();
    final List<DestinationVenue> fullList = List.from(baseVenues);

    final String cityName = location.split(',').first.trim();
    final String stateName =
        location.contains(',') ? location.split(',').last.trim() : location;

    final categories = [
      '5-Star Luxury Resort',
      'Royal Palace Venue',
      'Heritage Hotel & Banquets',
      'Oceanfront Beach Resort',
      'Riverfront Eco Lodge',
      'Grand Ballrooms & Lawns',
      'Hilltop Valley Resort',
      'Boutique Heritage Villa',
      'Luxury Tent City Resort',
      'Lakeview Palace Hotel',
      'Fort Heritage Resort',
    ];

    final venuePrefixes = [
      'The Grand',
      'Royal',
      'Imperial',
      'Taj',
      'Leela',
      'Oberoi',
      'JW',
      'Welcomhotel by ITC',
      'Fern',
      'Fortune Park',
      'Radisson Blu',
      'Courtyard by Marriott',
      'Hyatt Regency',
      'Novotel',
      'Sayaji',
      'Club Mahindra',
      'Sterling',
      'Vivanta',
      'Lemon Tree Premier',
      'Ananta',
      'Heritage Haveli',
      'Sun & Sand',
    ];

    final venueSuffixes = [
      'Resort & Spa',
      'Palace Lawns',
      'Grand Hotel',
      'Eco Lodge',
      'Heritage Banquets',
      'Beach Resort',
      'Valley Retreat',
      'Riverside Resort',
      'Palace Pavilion',
      'Luxury Suites',
      'Lakeside Lawn',
      'Fort Resort & Spa',
    ];

    final images = [
      'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800',
      'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=800',
      'https://images.unsplash.com/photo-1540555700478-4be289fbecef?w=800',
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800',
      'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=800',
      'https://images.unsplash.com/photo-1547471080-7cc2caa01a7e?w=800',
      'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=800',
      'https://images.unsplash.com/photo-1477587458883-47145ed94245?w=800',
      'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=800',
      'https://images.unsplash.com/photo-1599661046827-dacff0c0f09a?w=800',
      'https://images.unsplash.com/photo-1509316975850-ff9c5deb0cd9?w=800',
      'https://images.unsplash.com/photo-1510414842594-a61c69b5ae57?w=800',
      'https://images.unsplash.com/photo-1544735716-392fe2489ffa?w=800',
      'https://images.unsplash.com/photo-1595815771614-ade9d652a65d?w=800',
      'https://images.unsplash.com/photo-1519225421980-715cb0215aed?w=800',
      'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=800',
      'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?w=800',
    ];

    final amenityPresets = [
      [
        'Royal Mandap Lawn',
        'Poolside Deck',
        'Valet Parking',
        'Bridal Suite',
        'Multicuisine Catering',
      ],
      [
        '5-Star Suites',
        'Helipad',
        'Glass Banquet Hall',
        'Fireworks Permit',
        'Luxury Spa',
      ],
      [
        'Riverfront Terrace',
        'Infinity Pool',
        '24/7 Butler Service',
        'Sangeet Stage',
        'Live Music',
      ],
      [
        'Heritage Courtyard',
        'Elephant Entry Route',
        'Marwari Catering',
        'Illuminated Mandap',
      ],
      [
        'Private Beach Access',
        'Sunset Cocktail Lounge',
        'Seafood Grill',
        'Acoustic Stage',
      ],
      [
        'Pine Valley View',
        'Bonfire & BBQ Deck',
        'Mountain Chalets',
        'Heated Swimming Pool',
      ],
    ];

    const int targetCount = 22;
    int index = fullList.length;

    while (fullList.length < targetCount) {
      final prefix = venuePrefixes[index % venuePrefixes.length];
      final suffix = venueSuffixes[index % venueSuffixes.length];
      final category = categories[index % categories.length];
      final imgUrl = images[index % images.length];
      final amenities = amenityPresets[index % amenityPresets.length];

      final String venueName = "$prefix $cityName $suffix";
      final double price = 25000.0 + ((index * 7500) % 95000);
      final double rating = 4.6 + ((index * 3) % 5) / 10.0;
      final int reviews = 35 + (index * 13) % 180;

      fullList.add(
        DestinationVenue(
          id: id * 1000 + index + 1,
          name: venueName,
          category: category,
          location: "$cityName, $stateName",
          rating: rating > 5.0 ? 4.9 : double.parse(rating.toStringAsFixed(1)),
          totalReviews: reviews,
          startingPrice: price,
          imageUrl: imgUrl,
          galleryImages: [
            imgUrl,
            images[(index + 1) % images.length],
            images[(index + 2) % images.length],
            images[(index + 3) % images.length],
            images[(index + 4) % images.length],
          ],
          description:
              "Premier $category in $cityName providing magnificent floral mandaps, luxury guest rooms, and royal dining for grand destination weddings.",
          amenities: amenities,
        ),
      );
      index++;
    }

    return fullList;
  }

  List<DestinationVenue> _getSpecificVenues() {
    final locLower = location.toLowerCase();
    final titleLower = title.toLowerCase();

    if (locLower.contains('kevadia') ||
        titleLower.contains('statue of unity')) {
      return [
        DestinationVenue(
          id: 901,
          name: 'Statue of Unity Tent City - 1',
          category: '5-Star Luxury Tent Resort',
          location:
              'Tent City 1, Dyke 4, Sardar Sarovar Dam site, Kevadia, Gujarat',
          rating: 4.9,
          totalReviews: 124,
          startingPrice: 50000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSRlpBHpTaLR8grd9oPEFWDEexXZa-23bhR_nviY885xg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQwr0GeFX0-glNwo3JzNbtk60q7AKJtfONSG3S1U69Ttg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQpOLC1NgoemkaH9J_xu5Hbfw_ICHRZg-r2KpPFBuwndw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRXtAjkpKecqv-Xnb15rePRq_VxuwUM6Xcc0GcwW9YLA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRHW0EuAkHfhoxJKVXU5rtebgIYXqbKZxWqm7moJbMzQ&s=10',
          ],
          description:
              'Sprawling luxury tented resort right next to Narmada river with royal dining halls, swimming pool, and grand mandap lawn for 500+ guests.',
          amenities: [
            'Riverfront Lawns',
            'Luxury AC Tents',
            'Helipad',
            'Multicuisine Catering',
            'Free Wifi',
          ],
        ),
        DestinationVenue(
          id: 902,
          name: 'Narmada Tent City 2',
          category: 'Eco Resort & Banquets',
          location: 'Tent City Narmada, Dyke 3, Kevadia, Gujarat',
          rating: 4.8,
          totalReviews: 98,
          startingPrice: 42000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSrusts9Ou629tKB4q5OwhlT0nCZJG0MO1VD5pUy5ZPnQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQFEjZ_IOs0MKYqyADiyExXuLzo3xxWtjYP99ouYs9XLQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSuTywUUXXh0A93peE1ErnCndbgBeEm2IlUXK-wlCV3jQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcScaZaxfsNdGh4DxKBeOvhdWq_QjDnbWoQcfg9mhm2y-g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRaMGkUSzM4HVA5TNTx-i4wyhdhLrp7qNttT3-tcThygg&s=10',
          ],
          description:
              'Eco-luxury villa resort surrounded by Vindhyachal mountains featuring sunset cocktail terrace and open amphitheater.',
          amenities: [
            'Sunset Terrace',
            'Glass Banquet',
            'Poolside Lounge',
            'Garden Lawns',
          ],
        ),
        DestinationVenue(
          id: 903,
          name: 'Unity Village Resort By Aalpine',
          category: 'Eco Luxury Resort & Cottages',
          location: 'Near Bhilvasi, Bhandara Gora Road, Kevadia, Gujarat',
          rating: 4.9,
          totalReviews: 86,
          startingPrice: 40000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQuoCCaaKtOEjKJxPy8l1tmi5TFxBAevBT8Ye1fL37fjA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRZc4bsXv5-YTlWMhPjsfqczEdRdb0H1nVkYEL3SlicjA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSOuu-Z-jVFHFzOohCzigB_rxGTXPbFBA1o6PW6SogtCA&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQsfe-2P77u7UsEKphKIihZIJqLVSZuNAP1EikR6lREBg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTmHVZt8-iRS2KrVzKJYMQFzlREVppNv6OYd_9pOQbc4A&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQJgx96eXdDENc6wRvuCeUkH6WnmOHnsKIE8_kJ2JXVaQ&s=10',
          ],
          description:
              'Beautifully designed luxury cottages surrounded by nature and mountain views. Ideal for serene pre-wedding & wedding events.',
          amenities: [
            'Mountain View Cottages',
            'Nature Lawns',
            'Swimming Pool',
            'Bonfire Area',
          ],
        ),
        DestinationVenue(
          id: 904,
          name: 'Villa Euphoria Resort',
          category: 'Luxury Villa & Resort',
          location:
              '9 KM from Statue of Unity Parking, NH 56, Kevadia, Gujarat',
          rating: 4.8,
          totalReviews: 74,
          startingPrice: 46000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRrV_M5vDUyU3AndpxAbJacxq-_REBvkxTj26fi0uNSvg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQPaPEreTEhk0ijv6mgYjzwS9t2NKFL2_0N5Azf3e9A2Q&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTbBLDywWGdQO5sEsbH7c8d5moUi-oLk68MaXbtrynlIw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQI7odMUS1AlYbLQ8jYBgX0OU_4tVDAOzBLpT4WyR54VQ&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTQ9YpbDwpvOSGXUekS-XxpwqrF2pFiowj7qTecNh_jSA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRGa0FiZZpeSr7HN1GZjhTW4x0zO8XBgGbp_42PtNEWjg&s=10',
          ],
          description:
              'Tranquil luxury resort beside the majesty of the Statue of Unity with private villas, swimming pool, and grand banquet hall.',
          amenities: [
            'Private Villas',
            'Grand Banquet',
            'Infinity Pool',
            'Valet Parking',
          ],
        ),
      ];
    } else if (locLower.contains('kutch') ||
        titleLower.contains('rann of kutch')) {
      return [
        DestinationVenue(
          id: 1001,
          name: 'Rann Utsav - The Tent City',
          category: '5-Star Desert Luxury Tent City',
          location: 'Dhordo, White Rann, Kutch, Gujarat',
          rating: 4.9,
          totalReviews: 185,
          startingPrice: 58000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ1R9qYgzksPJIvT50FZR7m74rU6oeby2FswghgdvYZdA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTrEp-6LNALw5U9cflhBee-56DORr93ggG1F_SDLyjPnw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQsweEiP9Au2IMljPAOXATcPcjaT_-3xZA6kGa52kGcXA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRNTK8YKUjgkkA25gTDGplAPt8IfYFbMvUPa0evAJeIXA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR5OW2zzgPe0kV6LuGZIu08PeNq8_mD76OAbVPBkNzw9w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR8dImKtNWcrxEe0aU_aberSfLfdGBo6tg2G22pssHAvA&s=10',
          ],
          description:
              'Premier luxury desert tent city with Darbari & Rajwadi suites, grand garba grounds, full-moon night mandaps, and authentic Kutchi cultural stage.',
          amenities: [
            'Darbari & Rajwadi Suites',
            'Moonlit Desert Arena',
            'Kutchi Crafts Bazaar',
            'Star Gazing Deck',
            'Golf Carts',
          ],
        ),
        DestinationVenue(
          id: 1002,
          name: 'Praveg White Rann Resort',
          category: 'Luxury Heritage Bhungas & Tents',
          location: 'Dhordo, White Rann, Kutch, Gujarat',
          rating: 4.9,
          totalReviews: 142,
          startingPrice: 54000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSt14C2R8DC2hJiRxg6sRDodwhL9KdLI_PSqqS6n8lWqA&s',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTFsWRFXtoSUH_CPcQseAZL6R6y_JjLWqzH-xT55bL0PA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSm-jTq2n3F_HH_vwLZukwSFOd4GS8e7eDLeY44TdI9jw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSCuxPRKlv3i5JyXm9XywNsevNLfY-RkaT9V38oSyEg3Q&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSak02RZE9w8KgCxtL5cL1tm8r-Q2L8RpgKaRwWmG0-gw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTsAEE5Pa0ZwjX0IlKhy-9Ont6otBnWLFR3OOy-8u6DqA&s=10',
          ],
          description:
              'Luxury redefined featuring traditional Rajwadi AC Bhungas and Swiss-style tents right at the entrance of the White Rann salt desert.',
          amenities: [
            'Rajwadi AC Bhungas',
            'White Desert View Mandap',
            'Cultural Performances',
            'Guided Tours',
          ],
        ),
        DestinationVenue(
          id: 1004,
          name: 'Rann Visamo Village Resort',
          category: 'Luxury Heritage Village Retreat',
          location: 'Dhordo, Kutch, Gujarat',
          rating: 4.8,
          totalReviews: 88,
          startingPrice: 44000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQfOqCB8_iq80XFIJqihwfU_1mVcr9O5SBYxzvRL9yV_Q&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRMENS73Vk-tyCDagtSGdGB4quZKb0x-3Kw9kiTA61szA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTmsjXaoDEIHvFUgCtcWlT8C8alCcblE8IHwSoCKwXOOQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTtHK8R8Rgo4R7ydIonKZkkNtBRnzVFQJXZXH56MLRXLg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR9Mu0zae9k8dLkMCsBkPchGPqGs2eD8etrG_kcp-Rz9g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT8uJb0hDhlLRcMI8XUWgT-MaGPiQKpoeJQQvowNknfSw&s=10',
          ],
          description:
              'Specialized luxury desert retreat offering refined traditional Bhunga stay, sunset terrace, and authentic Kutchi dining banquet.',
          amenities: [
            'Luxury Bhungas',
            'Sunset Terrace',
            'Kutchi Thali Restaurant',
            'Bonfire Area',
          ],
        ),
        DestinationVenue(
          id: 1005,
          name: 'Rann Kutch Resort',
          category: 'Heritage Eco Resort',
          location: 'Gorewali, Near Dhordo, Kutch, Gujarat',
          rating: 4.7,
          totalReviews: 76,
          startingPrice: 38000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcShX2M3uqnZADXA3MGVCeVfsF4DnU8_qLejgvFbTIa-VQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRBPeO3LOFlwdfXgqu2RzI77Gnas7bkwH_NbdA9nimnmg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRFz2SP7S9cetaxPgm-4gOoe2EnvCqb_K8LlEMxXJqgWw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTL4psBFNtvo3K0UAO4P7V_zMeOUYZcC1nndQUqavC_nw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTL4psBFNtvo3K0UAO4P7V_zMeOUYZcC1nndQUqavC_nw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ2c2IIiVVJ85nGRpFe2NdvrCuXoO9dDUBEFITsPngfsQ&s=10',
          ],
          description:
              'Vibrant desert resort featuring traditional mud cottages, open-air wedding lawns, and cultural sangeet night setups.',
          amenities: [
            'Mud Bhungas',
            'Sangeet Lawn',
            'Folk Music Ensemble',
            'Free Parking',
          ],
        ),
      ];
    } else if (locLower.contains('gir') || titleLower.contains('gir forest')) {
      return [
        DestinationVenue(
          id: 1101,
          name: 'Woods at Sasan Eco Resort',
          category: '5-Star Eco Wilderness Resort',
          location: 'Sasan Gir Jungle, Gujarat',
          rating: 4.9,
          totalReviews: 78,
          startingPrice: 42000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRjVPY1WR_tqH28RWi1RtXSPJZIVCDurnpXZnOSeByl9g&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT_3tt7ZI520pJbsPPcb6J3HvwaZKhbZAegaWjo6dTbgg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT95XyxDq6TveaFnJWYOIx4WXyGESzab00CKqmWonNtTA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQHu9ARoa1zHkguZN5CYnQOctc9GrauotjF6Gu1Fm_h2Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ5jttkBm8nwV8PGM-TnWF5GNIqp9WEGthNutgwG0Ghpg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQRsFVtMps_8BHOhTReFVHa1bbvlslueO64EKpEB63BLg&s=10',
          ],
          description:
              'Luxury eco-conscious jungle resort nestled in mango orchards and teak forests with open-air floral mandaps.',
          amenities: [
            'Teak Forest Lawns',
            'Private Villas',
            'Organic Kathiyawadi Kitchen',
            'Spa & Wellness',
          ],
        ),
        DestinationVenue(
          id: 1102,
          name: 'Aramness Gir Safari Lodge',
          category: 'Wilderness Luxury Hotel',
          location: 'Gir National Park Border, Gujarat',
          rating: 4.8,
          totalReviews: 54,
          startingPrice: 60000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR46fW-HoulUQJtEIUxKx2PUM06PWIlxTeSv6KQiY-9TQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQaUSebsJYo3gHuKUPxzSVGijfZic-d5EnZMp-xM0c_6Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSYejBrlZurJz5b-djjt_2WiBbGkA7TzFp7TSipBbJWQw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQH1SsAAMmQ3ZOF6nVcIEt0tSvoSUQbzO8QCgQleNKS9w&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTHQedvYbVvjlNDss12ObJjuZ_eXwThhWa0RdLSLxr4ZQ&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQvJAxoHUZMjq2EJIV3tXc8HuOmQTy7KTYg_Vh5oD-ctA&s',
          ],
          description:
              'Ultra-luxury safari lodge crafted with local stone and wood, perfect for boutique wilderness weddings.',
          amenities: [
            'Plunge Pools',
            'Courtyard Mandap',
            'Butler Service',
            'Wilderness Safari',
          ],
        ),
      ];
    } else if (locLower.contains('dwarka')) {
      return [
        DestinationVenue(
          id: 1201,
          name: 'The Fern Sattva Resort, Dwarka',
          category: '5-Star Luxury Eco Resort',
          location: 'Jamnagar-Dwarka Highway, Dwarka, Gujarat 361335',
          rating: 4.9,
          totalReviews: 145,
          startingPrice: 48000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRKDwobIqbT4I4R8xAIOdAlHOrG2rRSyFvwPtAwcORvbg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRSTlVRLa7JuklcEQWWPM4OxJvzWxrEkbOp-OhNs7gF0A&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR3u-4BTEToPUnP2ypHB58aiLIczpoDipVqaPWuIVWjJQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQWjHPjRLhFuYcIDGZv-bGw8WyGyxIgEGyjgW484SS6zw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTy1EHJ2VXwoppVdm0RwAdIVXYbekbreK_ZWqWPK3_yGg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTvmM8JMt9mx5w4R9tS9LoaZpvJ4pxKKDO47cyf646M1g&s=10',
          ],
          description:
              'Premier 5-star eco-luxury resort spread across lush green acres near Dwarkadhish Temple, offering grand event lawns, wellness spa, and pure vegetarian feast catering.',
          amenities: [
            '8-Acre Event Lawns',
            'Pure Veg & Jain Dining',
            'Wellness Spa',
            'Swimming Pool',
            'Bridal Suites',
          ],
        ),
        DestinationVenue(
          id: 1203,
          name: 'VITS Devbhumi Hotel & Resort',
          category: '4-Star Luxury Resort',
          location: 'Station Road, Near Dwarkadhish Temple, Dwarka 361335',
          rating: 4.7,
          totalReviews: 98,
          startingPrice: 38000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT5-h3-6Vo9nL8stfVQRwkHrNPvzYHnbq8xsPNAfGeXPQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTUNlwwuwiz5tpviUJ2_eALaFwIuUpY4BO0P4FcBy8fKA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQHe1apbAXNspMChn-2a879q-Bqj26y-X4xN1Duclp-7w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTA-F7EbFpHLdmEJjrjpiwQAQyyd0kYKU4ADZccbJ4NLQ&s=10 ',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSRCKRRWsSxv4-Tdo0od3QCzuB3i4aAFF6TXJAmyRTeqw&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTViLubxpmD6yu0FQ3hYmCTLhA4QIB9fi2xRtmbGGSpOA&s=10',
          ],
          description:
              'Popular luxury resort featuring traditional Gujarati architecture, wellness spa, ocean view banquets, and shehnai welcome.',
          amenities: [
            'Temple View Lawn',
            'Wellness Spa',
            'AC Banquet Hall',
            'Valet Parking',
          ],
        ),
        DestinationVenue(
          id: 1210,
          name: 'Shivrajpur Beach Resort & Camping',
          category: 'Coastal Sunset Beach Resort',
          location: 'Shivrajpur Blue Flag Beach, Dwarka 361335',
          rating: 4.7,
          totalReviews: 54,
          startingPrice: 34000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQO_y32B_Rr6MVmxM0cnYL05mkGUJdKV4z-wzAwUInK9w&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcScnyP8yUwoEIjtGtE0DYd5iNx0Xy2fC238LOpl2vUTXQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSxI1kZ9yoY44Uh5j24i2Yf4q9iZAz1JnBvlKdoB7H96Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRh9-sUoitowuob7X7P_w1L2zdrVsPLw80gOCyzItawCA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRtJiz66Iq1xO7B71dtEsAdq7exyF3IyM0e4kkU3l1YXw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTJzFn6cnA0Vhbz4WVEAC3LBDwUPkt387814vpI05xAyg&s=10',
          ],
          description:
              'Exclusive beach resort & luxury tent setup right at Blue Flag Shivrajpur Beach, perfect for white sand sunset mandap vows.',
          amenities: [
            'Blue Flag White Sand Beach',
            'Sunset Mandap Deck',
            'Luxury AC Tents',
            'Seaside Barbecue',
          ],
        ),
      ];
    } else if (locLower.contains('vadodara')) {
      return [
        DestinationVenue(
          id: 1301,
          name: 'Laxmi Vilas Palace Lawns & Banquets',
          category: 'Royal Palace Venue',
          location: 'Jawaharlal Nehru Marg, Vadodara, Gujarat 390001',
          rating: 5.0,
          totalReviews: 195,
          startingPrice: 150000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTP7KA-_QcRq9jJpqF-B4PUry-IWe1i8oUiGpqs_ymBnA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRmwgGLeevYuaUi2d9qfvRwfmPa0fdicLuNb-RVezfT0A&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQh3k033QzVVwUSa-W--LmlToX2IqSCedU6vT6J9qEZaA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTj9330Ds8EEoQ_PYG_sa5A4A26C9jXZWJuFAmXgG2uhQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSgUAj9S2REbCMYT12FgvEQ4zluZwNnCLWxHIsHdSayEw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcReABl1hz-punKks6Xf86sO57ijjvhFD9fnKaUPA4QfDA&s=10',
          ],
          description:
              'Grandest royal palace estate in Gujarat featuring majestic Indo-Saracenic architecture, marble courtyards, and royal elephant procession pathways for up to 3000 guests.',
          amenities: [
            'Royal Palace Courtyard',
            'Maratha Imperial Decor',
            'Elephant Procession Route',
            'Helipad',
            'Bridal Suites',
          ],
        ),
        DestinationVenue(
          id: 1302,
          name: 'Vivanta Vadodara',
          category: '5-Star Luxury Hotel',
          location: 'Akota, Vadodara, Gujarat 390020',
          rating: 4.9,
          totalReviews: 128,
          startingPrice: 65000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTLX0v3WXMGdJ6UlK7zd8CyZkuQolily-jwGK_00BiDlQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRgkWNWVZgiodBMJqtgaUraBtDreQSZIag0nnktV90jxA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_GZf8714kCNQso2LdHeQKF3sYp25xs6VhAG0DFHGUdA&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ7KVUvq1QBq0KGaQvyH2Vob2OvCKRMkB__NJUnwA9oew&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRy3i-Kh6H-jmCD2wlb2psAnEhJxFG4fF3sRtsUwSMLQA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRtzeEGFnpnQ4TH0Ub6p8HaecGIxODtGKKUaWNGS7NtA&s=10',
          ],
          description:
              'Iconic 5-star IHCL luxury hotel offering pillarless grand ballrooms, manicured pool lawns, and exquisite fine-dining catering.',
          amenities: [
            'Grand Ballroom',
            'Poolside Celebration Lawn',
            '120 Luxury Rooms',
            'Spa & Salon',
          ],
        ),
        DestinationVenue(
          id: 1303,
          name: 'Courtyard by Marriott Vadodara',
          category: '5-Star Luxury Hotel',
          location: 'Subhanpura, Vadodara, Gujarat 390023',
          rating: 4.8,
          totalReviews: 115,
          startingPrice: 60000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSj8Of1NbYrDVGoYEKBVXKqE5q9a39n-sZJUVWxDo3xaA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQPPOXLiYcsHoRqs2yyyD05qyOvKnUdxANmUqSQQo9dQA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQK4nZunmD30Mfbu_YAwFQFWdFC3u2UFpRseY51_aD36Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQxIJEaYQ9Tmon7VRKp4oySCp2jwYG1k1x2PmVk7O10BQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSL1uiU4eBDQGCufxsUOaE4yoWCryvyagjjTxl1bTuY6g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRTX6it3xbWmIvPbtl8Yv_7EN21SOEMetM-ZiN6S-UFnw&s',
          ],
          description:
              'Modern luxury 5-star hotel in Subhanpura featuring elegant chandeliers, contemporary banquet halls, and international culinary team.',
          amenities: [
            'Marriott Banquet Hall',
            'Rooftop Lounge',
            'Bridal Suite',
            'Valet Parking',
          ],
        ),
        DestinationVenue(
          id: 1304,
          name: 'Welcomhotel by ITC Hotels, Alkapuri',
          category: '5-Star Heritage Luxury Hotel',
          location: 'Alkapuri, Vadodara, Gujarat 390007',
          rating: 4.9,
          totalReviews: 104,
          startingPrice: 58000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSpb3O8uTE6Fy-HMM9aAdWrxe5mEuAOKogqsgKW4D4kVg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR3L0jg1y4z_Q_xZ4rspCdqs9j5kGvCCOW2Igg4d8bs9g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQFit0vgVQPQurHo_X0jwCiKPOK3GFv_v8QOajIsL5l1g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQpM-eOkSqRBq1z9iSLR3Ocl2OYyV7czmuWa7Y8tC5BNg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRcauGfeS8UZQ-jxryJLRToUi0n9A2P_KwvPql-YLKNqw&shttps://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRcauGfeS8UZQ-jxryJLRToUi0n9A2P_KwvPql-YLKNqw&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTimu1axIs13pC_6ASp9ZE7rkoRsNd78iRp-nNbYZwrgw&s=10',
          ],
          description:
              'Prestigious 5-star hotel by ITC offering royal Gujarati hospitality, grand celebratory halls, and signature royal feast dining.',
          amenities: [
            'ITC Imperial Banquet',
            'Royal Gujarati Feast',
            'Poolside Lounge',
            'Luxury Suites',
          ],
        ),
      ];
    } else if (locLower.contains('surat')) {
      return [
        DestinationVenue(
          id: 1405,
          name: 'Meraki Riverfront Resort & Lawns',
          category: '5-Star Riverfront Resort',
          location: 'Tapi Riverfront, Surat, Gujarat 395009',
          rating: 4.9,
          totalReviews: 92,
          startingPrice: 65000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSJu_i3PaLeeOEneENF23jqTZJY0VKS02KgAG_eQNs7qA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTART97kzeJXbQwrRpKf5wGexqHKP7gGu5h8OOQ_5eQ-w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQWoK17mehLWItSSMPl21otmWgKl8PcvZTm07JexZR7bw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRm9GpeeEe0z_HY7XztfDNxJZ_heazu6Q-zlV5RBteGcA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTP9tVM3rCvkf48qej2JceHPE8P4PHhpHRx1iDX5UGsiQ&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_Wjl7uP14qo-Jgj5tgnugmINxvisoz-go9AermZnIAQ&s=10',
          ],
          description:
              'Ultra-modern riverfront resort featuring diamond-crystal mandap installations, floating banquet stages, and panoramic river views.',
          amenities: [
            'Floating Mandap Stage',
            'Tapi River View',
            'Diamond LED Decor',
            'Surti Gourmet Kitchen',
          ],
        ),
        DestinationVenue(
          id: 1406,
          name: 'The World Surat',
          category: '5-Star Luxury Resort Hotel',
          location: 'Shakti Nagar, Dumas Rd, Surat 395007',
          rating: 4.7,
          totalReviews: 84,
          startingPrice: 52000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcShawl2L8yrXf9c7hFPFjSWHD4tVPzEGnO2agrp12-QDg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRxDb8MkWrduTM9rwn9aSFaJbbqZK6KcAngh2-pMBfyzA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_79NowHmybwYClygf-9ceaDZqUMxQWUHfIrDNSrjnMQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRG63TJkTIbYglfkf0NLFyhIcrQ_ucdk-384uHDyci-3w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRs8j1SIICvgRp5RDsZ-YQgg_UZHXeLXeCmjngpljO0FA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSXCsu1kvEYauFFxg7Gk4jEb5VZk8lIlyk01r8QqaXwHw&s=10',
          ],
          description:
              'Tranquil luxury resort offering serene garden wedding spaces, fine-dining banquets, and spacious guest suites.',
          amenities: [
            'Garden Wedding Lawn',
            'Grand Dining Banquet',
            'Quiet Luxury Suites',
            'Free Parking',
          ],
        ),
        DestinationVenue(
          id: 1407,
          name: 'Hilton Garden Inn Surat City Centre',
          category: '5-Star Luxury Hotel',
          location: 'Ring Road, Surat, Gujarat 395002',
          rating: 4.7,
          totalReviews: 76,
          startingPrice: 48000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTfnlTRWk5MEQlaatSpuim3RnrmVSsijxmTWQr5BMnfXA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ3Vj09LQllAN6qjFFh40FHG0D7oMtAfX22webppuz5Vw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ3Vj09LQllAN6qjFFh40FHG0D7oMtAfX22webppuz5Vw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcToprbJ2EY34b94u0G_te1u9h_av77qU7kDkavVu3uQGg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQYd7at2q8mkIASH3aHM55Ab0K4TWKMxYiQ6gQmT_3ceQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSeqjhqyLsgK4xVAYHGcsN4X2Fu5eWQ40Q2syUxi3W5lg&s=10',
          ],
          description:
              'Central 5-star hotel featuring modern celebration ballrooms, executive lounge, and international chef menus.',
          amenities: [
            'City Centre Ballroom',
            'Executive Lounge',
            'Gourmet Kitchen',
            'Spa Service',
          ],
        ),
      ];
    }  else if (locLower.contains('udaipur')) {
      return [
        DestinationVenue(
          id: 101,
          name: 'The Oberoi Udaivilas, Udaipur',
          category: '5-Star Luxury Resort',
          location: 'Haridas Ji Ki Magri, Lake Pichola, Udaipur',
          rating: 5.0,
          totalReviews: 240,
          startingPrice: 160000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTZdLg8gf0s7BfEz6tTVYlp5Oba_Xb0h64cJJ960MgObA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQv6Vmw37Mk1cy-FQCP3upY0d4sNtyqJIwkwjHhzkepxA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSCB1_CO7jpeBjnR0a35ghxW87ogqQAuF7hdGdrZ817cw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQWe-G8Ts7n4qBoH5DilRKQlmDMv2ukGcOXna52RW6Byw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTHi3LZloSwL9r8xQgYSYMOzTdx2_hRiaHgG_gIlRQ2gQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTp-k-0774yDxhkLgyzvTVFVDbvBYO4sbLomZ0zWdIQiw&s=10',
          ],
          description:
              'Ranked among the top luxury resorts globally, featuring royal Mewari domes, reflection pools, lakeside mandap lawns, and boat arrival dock for couples.',
          amenities: [
            'Private Boat Dock',
            'Reflection Pools',
            'Mewari Lawns',
            'Royal Butler Service',
            'Fireworks Deck',
          ],
        ),
        DestinationVenue(
          id: 102,
          name: 'Taj Lake Palace, Udaipur',
          category: 'Heritage Floating Palace',
          location: 'Lake Pichola, Udaipur, Rajasthan',
          rating: 5.0,
          totalReviews: 215,
          startingPrice: 180000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRQdtO5yOrgEBgitvYi_3TJF3gEF2_WV5SdskDHGe0Aiw&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR61RP49XDdvc161zseM9Y0jxOvyWnB_V7T8MYEeY4pNw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQOQKi9rj4-gsHFjhxdnCXFZTa3_Kqr0ktL4wQIDz6nIA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTlrvRQK2QzcTkd_SWhmaAr61eDDOWd97JnhrsiKllkoQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTEjBs4BaKsXOz9JmlL7yCOQ53k1heTG56T1JGHO2P5CA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRuSZt-p9qb95i9JjUKUVQMHgwVEm9aUvgmYyXe0jI3xw&s=10',
          ],
          description:
              'The iconic 18th-century white marble floating palace in the middle of Lake Pichola offering royal heritage courtyards and fireworks over water.',
          amenities: [
            'Floating Palace Mandap',
            'Royal Marwari Feast',
            'Shikara Procession',
            'Heritage Suites',
          ],
        ),
        DestinationVenue(
          id: 103,
          name: 'The Leela Palace Udaipur',
          category: '5-Star Lakeside Resort',
          location: 'Lake Pichola Shore, Udaipur',
          rating: 4.9,
          totalReviews: 195,
          startingPrice: 145000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSpmh8MWdosAd0wRPOxoCDlEAfcxQ42pHmLZx32rOQuRg&s',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBpmJpvKQD_k4oJnPDBwF1OSdaQEU-cd0fSpSkShaxVQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTaHW-c8ybXHPZcVD-Vob2xg_wcGzrE_1soMu6eueyqXA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQMWwRTc8fKeY_CblEkqyLiwkez40OxSOKiYOjgRJICQg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT73jXbLFmroXyfNRHPcXxo6QiwxqH6X9FzizNzpttdSw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT0nHk9ZYer3FzGzUwCREAcTdiiS31-y3S9ecYbAVMOng&s=10',
          ],
          description:
              'Ultra-luxury lakefront palace resort boasting royal Mewar architecture, crystal chandelier ballrooms, infinity pool, and lakeside sangeet terrace.',
          amenities: [
            'Lakefront Mandap Lawn',
            'Crystal Chandelier Ballroom',
            'Infinity Pool Deck',
            'Helipad Access',
          ],
        ),
        DestinationVenue(
          id: 104,
          name: 'Jagmandir Island Palace, Udaipur',
          category: 'Historic Island Palace Venue',
          location: 'Lake Pichola Island, Udaipur',
          rating: 4.9,
          totalReviews: 180,
          startingPrice: 150000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSrbZEYzFcmShhh7WqW5h4AMiAugxTlGfcxUG9TAP20EQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRUnH7xeGRJ8fgNKqFSXZM-goLsAAMmREKSRTGbli2CUQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSE1BbsDhiVH8iZD1AafShUeOZZZtlQN9PV7UCYgnjkWA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTYempznXYc4KEEEtq7FI0oyLFKntJwYTU4nOeN07zMJg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQuefS2n3rsKfpDxl6y4QuOsYBgQ2N_-T0fdsSfcRYFWA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSaRo5CxU_8q-ILtU4AcOEIzbZLhfyAku8c1CSGHDUXuQ&s=10',
          ],
          description:
              'Historic 17th-century marble palace on an island in Lake Pichola, famous for celebrity weddings, royal elephant statues, and evening illuminations.',
          amenities: [
            'Island Palace Mandap',
            'Royal Marble Courtyard',
            'Shikara Guest Entry',
            'Illuminated Towers',
          ],
        ),
        DestinationVenue(
          id: 117,
          name: 'The Royal Retreat Resort & Spa, Udaipur',
          category: 'Luxury Boutique Resort',
          location: 'Badi Hawala Road, Near Badi Lake, Udaipur',
          rating: 4.7,
          totalReviews: 135,
          startingPrice: 75000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQIIe9n6Mb_5zeYBvruUXN2_ezna41P5o_Ce9rCVy9vPQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcREdZ08m1aKsFibG4rTilCFnV7SvG3N5EGnziDhPnFMJw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSmy6921uaLtMi8uN5cn__SSHSNg9bDuKlT9SPEzjxq-g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRmCYCSTlxiF8yX8POb8cNaJqtlzPxQ1t5oIjtzfRTYCA&s=10  ',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQXjj3tf_WBaKxtvdZn0gNnPPiW8UtQYhZnD63DoAwYmg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTPGTb-eeyJn_TffprlRs8lQcnpimTUyMJdA7dTKLWBAA&s=10',
          ],
          description:
              'Lush boutique resort surrounded by Sajjangarh monsoon palace sanctuary, filled with rare antiques, sculptures, and forest lawns.',
          amenities: [
            'Sajjangarh Sanctuary View',
            'Antique Art Decor',
            'Forest Garden Lawns',
            'Poolside Mandap',
          ],
        ),
      ];
    } else if (locLower.contains('jaipur')) {
      return [
        DestinationVenue(
          id: 201,
          name: 'ITC Rajputana, Jaipur - a Luxury Collection Hotel',
          category: '5-Star Luxury Heritage Hotel',
          location: 'Palace Road, Gopalbari, Jaipur, Rajasthan',
          rating: 4.6,
          totalReviews: 7700,
          startingPrice: 95000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSlNIHCsUcY8WD697kr9nHXfLDKbNxE124st0zjxHzAAg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQXQ92223IKmw28whpwrRvuYc4jh9l4BvFw7_wzXFHhEQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ2ov4DXbC6DyTq3Nx9A_b5hSHfYWC67i_c7MVLxKBfHQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQmvtGef8AEc66fuutaNBWEz0jxZ8ep1QtTLwXM3QgnjQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTXIkqOE8gDomII5YEeNiMOTuhdBdEJ-P6Op0fp0-3H2g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTuKYSlL0HSI3BEzA0pp23eWIdltMMw08YCRbA8RVgyUQ&s=10',
          ],
          description:
              'Traditional Haveli-style luxury architecture inspired by royal Rajasthani stepwells, courtyard gardens, and regal banquet halls.',
          amenities: [
            'Stepwell Pool Courtyard',
            'Royal Haveli Suites',
            'Multi-Cuisine Gourmet Dining',
            'Kaya Kalp Spa',
          ],
        ),
        DestinationVenue(
          id: 202,
          name: 'Rambagh Palace (Taj Hotels)',
          category: '5-Star Royal Maharaja Palace',
          location: 'Bhawani Singh Road, Jaipur, Rajasthan',
          rating: 4.9,
          totalReviews: 8138,
          startingPrice: 135000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSVA1MUNaXiOt1i8KMZP2lJsaMLZ7qMsPqax5RZgpWCew&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQrBhdzMja6nRISmsoR0dxs2h8UXl1rZXGX_Wq1emfFrg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3mVR_9VdvCniHzRdqawSX6Wk51O00LxjLG9NebIUl7g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTN0kzoFVjxxr2YyLifkX2Ybf3Fo71PTzb6edIZ_yOWxw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR6dFxoGus7CysNYnsO9e5GGceDxTTGHlw6ivcKFpIweA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSdKgG4bHLy1Wj2tNYQWwTVBp9THXRwT6s9psw_mmsijw&s=10',
          ],
          description:
              'Former residence of the Maharaja of Jaipur, featuring 47 acres of manicured Mughal gardens, historic regal suites, and iconic royal mandap lawns.',
          amenities: [
            '47-Acre Mughal Gardens',
            'Maharaja Luxury Suites',
            'Royal Elephant Welcome',
            'Taj Fine Dining',
          ],
        ),
        DestinationVenue(
          id: 203,
          name: 'Taj Devi Ratn Resort & Spa, Jaipur',
          category: '5-Star Architectural Luxury Resort',
          location: 'Jamdoli, Agra Road, Jaipur, Rajasthan',
          rating: 4.9,
          totalReviews: 2436,
          startingPrice: 90000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS7tGmTQcZYNtk2NlvtSUw3CcJMPIsmUJp4yIiM2Ijobg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR2eJGuCTN1J77tsMzMXVTJXtsQvdAyv049AmpQ4JGXUA&s=10  ',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTyURj6ZSjCaA6H3Qhp33uVY-Sr-4VaLP8wMs_3lFw16Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTFOZbGi5_GRwM0mLSmbHUvWj3i_5130XdgHBExnHpHuA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQwreaC25kKhluXjQIbVW_wzqDFKy9Ls8FWR4jd2RXFHQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRsyxv6wdWpwbUXQ-VS81FyClvGF9nwScIHH5xJHVhUmg&s=10',
          ],
          description:
              'Avant-garde jewel-themed luxury palace resort set against the Aravalli hills, featuring geometric mirror maze courtyards and open sky mandaps.',
          amenities: [
            'Aravalli Sky Lawns',
            'Mirror Pavilion Mandap',
            'Jiva Spa Sanctuary',
            'Infinity Pool Bar',
          ],
        ),
        DestinationVenue(
          id: 204,
          name: 'Hotel Royal Orchid, Jaipur',
          category: '5-Star Luxury City Hotel',
          location: 'Tonk Road, Durgapura, Jaipur, Rajasthan',
          rating: 4.5,
          totalReviews: 3120,
          startingPrice: 75000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRtDDah5CRpgAEYVzjdTxeVuKTyiAq4O-qHMDv3TrVkbA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQoz6OV6OkqIEACSeUK_exSVFRHqY_KkiFPPpe8W_8Wag&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT7Cwb-cH_KD_bchm9m7lrGOslWUpAYz83tsVzLxzTVlA&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQwDq3BdeDZ4EOpWX_JP0Kjq_ekbrlouSOjGFmVcwTScw&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRfNXEQ6Dc1BVRjs7WptGPtavVlovHI9dPr0dbofNWxsw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQH05iA02g3XRH36ObQA4aigsQ2pzA_wvNQgL3uZUnC4w&s',
          ],
          description:
              'Rooftop plunge pool hotel featuring lavish crystal ballrooms and manicured cocktail lawns near central Pink City.',
          amenities: [
            'Rooftop Plunge Pool',
            'Crystal Ballroom',
            'Multi-Cuisine Dining',
            'Luxury Suites',
          ],
        ),
        DestinationVenue(
          id: 205,
          name: 'The Oberoi Rajvilas',
          category: '5-Star Luxury Fort Resort',
          location: 'Goner Road, Jaipur, Rajasthan',
          rating: 4.9,
          totalReviews: 3450,
          startingPrice: 120000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT1zOBnOwJ8kSmKzLKaR5qh9O6CKmpZCdg652fjAxWeFg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRnUOFS0sPDS8l_oPB3FwgBFYGJokMy6i9fAQwXSzZ0tA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTpKiYnxvpeUiwonlgCEhvP7feDdahh_gHdO8lCGfkp3g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQKMuEpVSf9V6LnLEFiadPV7V66OZpBG5iGt3QhZUSkGQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRYopeQkmjmcSK1j81HA2C6E0_M8fSdwIoalMFtCRpq6Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQxLSeIxSSCiZuvKIJSfaheAyLIYgHqVPI0CLUCLgXQmw&s=10',
          ],
          description:
              '32-acre fort-style luxury resort featuring private pool villas, royal tented canopies, and 280-year-old Shiva temple courtyards.',
          amenities: [
            'Private Pool Villas',
            'Royal Luxury Tents',
            'Spa & Wellness Sanctuary',
            'Fort Architecture',
          ],
        ),
        DestinationVenue(
          id: 206,
          name: 'The Raj Palace',
          category: '300-Year Grand Heritage Palace',
          location: 'Amer Road, Jaipur, Rajasthan',
          rating: 4.8,
          totalReviews: 1850,
          startingPrice: 110000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQBiLmOlsJzKYo4i8fnmsASVUAwRPJzkZtg90wOB30QZw&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR2hqaq0oaXmnmf44ccXM1h_39ON1csutYAq9vuKBMocA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ_StA_-CKWN8Ehpmu-ZXG_9EWvaA__Wm00mLBS3tbkFw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQUMCZiBuTdEe3nuXn42QYPHZmZqn3hyv5nMdbm3krwLg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQJbFRAmzwUhoT3ywlpK6JxfysM9wnXWCEyWvjfrAeYvQ&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTUdwL2AmxWLnVzYFHpQmIr5frf_TdFjUOft7_fqXxVCw&s=10',
          ],
          description:
              'Restored 1727 AD royal palace featuring museum suites, crystal chandeliers, gold leaf courtyards, and royal Darbar halls.',
          amenities: [
            'Gold Leaf Darbar Hall',
            'Royal Museum Suites',
            'Courtyard Mandap',
            'Royal Charbagh Garden',
          ],
        ),
      ];
    } else if (locLower.contains('jodhpur')) {
      return [
        DestinationVenue(
          id: 601,
          name: 'Umaid Bhawan Palace (Taj Hotels)',
          category: '5-Star Royal Palace Resort',
          location: 'Circuit House Road, Jodhpur, Rajasthan',
          rating: 4.9,
          totalReviews: 4850,
          startingPrice: 150000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTWFVt3eYdV7gqMS041ZAUmGeygi8nXQXOArZUZOeZsMQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRR8CBOFpNCAndnQUWYxihK5EgOVxqa50Uclwq-Ipoa3g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR0GxqEZISWAKHoWUz_Cz746X4I4sLxNO2S-rIpBupZaw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQc6kWJX_ETABRPqH2SyEagpRMYCKbHADfmdijXhhTj9g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRVtf_d1qDY2x2PSgTM6-gHYAGimMeQFZKYTDjm1BpT-Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQp6y4Hophlk1bGc2zljRzbowrKU7SvV9dit2KVfBJunQ&s=10',
          ],
          description:
              'One of the world’s largest private royal residences, set across 26 acres of manicured gardens with Baradari mandap lawns.',
          amenities: [
            '26-Acre Baradari Lawns',
            'Royal Palace Suites',
            'Taj Fine Dining',
            'Vintage Car Museum',
          ],
        ),
        DestinationVenue(
          id: 602,
          name: 'RAAS Jodhpur',
          category: '5-Star Fort View Boutique Resort',
          location: 'Tunwarji ka Jhalra, Makrana Mohalla, Jodhpur',
          rating: 4.9,
          totalReviews: 2150,
          startingPrice: 110000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR7mGuq0veXfRdFpeF0B0KzG7hl_PR_Z87wf54dWdP-_w&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRw3YmEyedaEYzTJbL2yOY0D8kpbMa9wVjkcgAq7QkZ3Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQlB2srMXaD77BjoOf--gMqjDF1aFDjuQ1juetR8co0EA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQK4woCGOeoB1bT-0erE8qkhIIkHxBlWsiBvKoVma4DAw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSLaigVmUqhZ-OR_GYU3jZle-YHCRv_7FIaxricb4PjeQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSZxoF_CfGVAGPcjytPLdRpvt-eHhivnyMVDHP9RAFfEg&s=10',
          ],
          description:
              'Luxury boutique 18th-century haveli resort with uninterrupted direct views of Mehrangarh Fort towering above the pool courtyards.',
          amenities: [
            'Direct Mehrangarh Fort View',
            '18th-Century Haveli Pool',
            'Stepwell Terrace Bar',
            'Al Fresco Mandap',
          ],
        ),
        DestinationVenue(
          id: 603,
          name: 'Ajit Bhawan - A Heritage Resort',
          category: 'India’s First Heritage Hotel',
          location: 'Circuit House Road, Jodhpur, Rajasthan',
          rating: 4.8,
          totalReviews: 1890,
          startingPrice: 92000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRjiz_JT64EbfGpsXudvRtGFvi5mPBDY_0XkfGAZKGjnw&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRxNFHkvhjwzYYAg9AHqhRhnlQXWUOdwzI-hYnRfBlm-w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQriPKM1EwLWnUJOTcGeDnAQx2fUEFE2bG1P-r1FClSaQ&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQPsNas-bRiAkPSsUf1jWD5wr1P9JAO0Fi_paB3MwCdLyRLOBp7F6odZaE&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQdr0mtvuR_fphWseDwl3A4dhbPznvQ09z8r25p-q6TRA&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSydty3aGmVtH7RCi2n2L8T6Iw_3x5LLlBS0yzhmqD1pQ&s=10',
          ],
          description:
              'Historical ancestral home of Jodhpur royalty featuring royal Marwari suites, stone courtyards, and traditional folk sangeet arenas.',
          amenities: [
            'Royal Marwari Suites',
            'Vintage Car Procession',
            'Courtyard Wedding Lawns',
            'Rajasthani Royal Dining',
          ],
        ),
        DestinationVenue(
          id: 604,
          name: 'WelcomHeritage Bal Samand Lake Palace',
          category: '17th-Century Lake Palace Resort',
          location: 'Mandore Road, Jodhpur, Rajasthan',
          rating: 4.7,
          totalReviews: 1420,
          startingPrice: 88000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRXbjeOZQFMQP98bFnoKEof2Xu3ZmkrNdH4FUF2Sk8yNg&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR-fUI4ZCzrP9gbLCV2BJ748FFZs9TdDZyYJ7GmqmIVmA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQj800j9Y1CdJsiesu3PxT8uZpojMLhRUfFP3XC8msnBw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTtTjOFkqs2YpPdoN1NXN5ZtqdwuCtdgA3bumbannx94g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQf2X2fpKDmitQGRxnhbBTfxpIgR3Kx08Gq0Wy7Vo4gwg&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRlllUZkjt7f5IxVZTRzfn11sQC3uDRFp_m2bYcEE6Jig&s=10',
          ],
          description:
              'Picturesque 17th-century red sandstone lake palace set amidst 60 acres of private pomegranate and lime orchards.',
          amenities: [
            'Private Lakefront Altar',
            '60-Acre Fruit Orchards',
            'Peacock & Horse Procession',
            'Heritage Sandstone Palace',
          ],
        ),
        DestinationVenue(
          id: 605,
          name: 'Taj Hari Mahal, Jodhpur',
          category: '5-Star Palace Resort',
          location: '5th Residency Road, Jodhpur, Rajasthan',
          rating: 4.8,
          totalReviews: 2950,
          startingPrice: 95000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSD7J577pMUQiAOMKWJll-yoXaqcGW7jo-lkjZiy1IUVw&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTHSK2TEhR8vukUKtnXqcKqRLxweDz6Y5ts8vkuz7OtNg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcScBfHh59NfpeSFqskgwsWgieMeBEUf8qVvfRcWSAjtxA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQgkkNbp_EvOZ0eqeht8ktae4alpmTuw-UAVjBodv2axg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcReuAf90YfeAfyb5vOhKWQUUrxuoSyZQ-O8wiG3LuhYmQ&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLjzVK-LF5AmvTFY3tu38BxjNj8yzl17CcfHpR2mYHPA&s',
          ],
          description:
              'Sprawling 6-acre resort incorporating 21st-century luxury with 14th-century royal Marwari & Mughal arch design.',
          amenities: [
            'Mughal Arch Ballroom',
            'Poolside Sunset Lawn',
            'Jiva Spa Wellness',
            'Taj Marwari Feast',
          ],
        ),
      ];
    } else if (locLower.contains('goa')) {
      return [
        DestinationVenue(
          id: 301,
          name: 'Taj Exotica Resort & Spa, Goa',
          category: '5-Star Mediterranean Beach Resort',
          location: 'Benaulim Beach, South Goa',
          rating: 4.9,
          totalReviews: 4850,
          startingPrice: 110000.0,
          imageUrl:
              'https://cdn.sanity.io/images/ocl5w36p/ihcl_prod/1d564a46cd0ba3a1f9ef8fabdfcd36961a85c7f7-1920x929.heif?w=1600&auto=format&dpr=2',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT65DvjZX1ZzMmRu3lsGlBrvUljbJm9USHDjtcB5TAH3Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3ATW_ytC0AosHyuTiPqa3vk7jGSFq-dJfGZDgHZry_A&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTI8F3mu3lXx4U6IhBF9k-iMphcvXMYI_rEm8aKblEupg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT65DvjZX1ZzMmRu3lsGlBrvUljbJm9USHDjtcB5TAH3Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTnJ1MCSSaJcw_hVP6JrVxnDqXj7qxnmpBfvZmRKX5Emg&s=10',
          ],
          description:
              'Mediterranean-style beachfront resort spread across 56 acres of lush gardens with sunset ocean mandap lawns and private pool villas.',
          amenities: [
            '56-Acre Palm Gardens',
            'Private Ocean Beach',
            'Sunset Mandap Lawn',
            'Jiva Spa & Pool Bar',
          ],
        ),
        DestinationVenue(
          id: 302,
          name: 'The St. Regis Goa Resort',
          category: '5-Star Luxury Beach Resort',
          location: 'Cavelossim Beach, South Goa',
          rating: 4.9,
          totalReviews: 3200,
          startingPrice: 125000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQlzAre2CIStU03PakwdzahKBNntNTp1K-QZPw6ihcNvQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZBCY2r49kbl1owhvYsUzyGWW14V6uZZK34N3AgHycjw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSZQmDvejVEjTgOc1xRCrbKDUUKZqxcAXs4UYMm5umwwg&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR_RawlbdJHSx60k67rS_YxWZPXJm5EkFIXYs4JI_Rnjg&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRqwDcARPWQrkkYYeaPK8TEAV5AQ9CLVQvoVLUUudfekA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR2d7AV7Xazptx2wfq3XpkDD0KWJw1xvMIeyzwM4aF-6w&s=10',
          ],
          description:
              '49-acre tropical paradise with private lagoons, golf course, white sand beach access, and signature Butler service.',
          amenities: [
            'Private Lagoons',
            'White Sand Beach Altar',
            'St. Regis Butler Service',
            'Golf Course & Lawn',
          ],
        ),
        DestinationVenue(
          id: 303,
          name: 'ITC Grand Goa Resort & Spa',
          category: '5-Star Village Luxury Resort',
          location: 'Arossim Beach, Cansaulim, South Goa',
          rating: 4.8,
          totalReviews: 3950,
          startingPrice: 105000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTGh-4Ojsq_jvFHf4Ns9A_KmmXqE0kW0nXD1xfCim1C0g&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRT46ISfiioInZrZ16ROLiJrsmf47lyboqckQ1Mkdq2TA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTpvkPz1GzQixRZYJI1s3SvLX_SN8vlmEwgsLOwt028Wg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQEvX1EM756RyPMlAd73Vni4U6o-GfSwhvlp00FAFp78Q&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQPXUKPjG3Vjd17GEUbUo29VPV1Z4psn2xczcYzbuK_Qw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQonZHqCgYuz-MoacqaYWyzZq0qal1ygR4Y_D2BYBXLfA&s=10',
          ],
          description:
              'Indo-Portuguese village-styled resort with multi-tiered lagoon pools, direct Arossim beach access, and coconut grove mandap lawns.',
          amenities: [
            'Multi-Tiered Lagoon Pool',
            'Direct Arossim Beach',
            'Kaya Kalp Spa',
            'Indo-Portuguese Architecture',
          ],
        ),
        DestinationVenue(
          id: 304,
          name: 'The Leela Goa Resort',
          category: '5-Star Riverside & Beach Resort',
          location: 'Mobor Beach, Cavelossim, South Goa',
          rating: 4.9,
          totalReviews: 4120,
          startingPrice: 115000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTxHnflHD4KNkRAeztdcHKyD91AOjysME_ZkRrHQfAgcA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRklYqKZIwWklQjSTW8D4cUidCZTmc6B1vkvemJM580og&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSj9J9dXq3U-3xyKT6gXnwMPuqAYY5tprkjpn54TP_GMw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQXBQi21zLOopCqJGV-Eklbz8DCNKkReKxe79nB7OXySw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRDLHPDfFehLzAcb0S_3HuDck-6khOd7wLvb-PXrjkuHg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRjhd9KXpNUStdE71ezczSEJj9tKtPcbIePnevGv9hF2Q&s=10',
          ],
          description:
              'Secluded luxury resort bordered by Sal River and Arabian Sea, featuring lotus lagoons, private beach, and royal Portuguese villas.',
          amenities: [
            'River & Sea Frontage',
            'Lotus Lagoons',
            'Golf Course Lawns',
            'Royal Villa Plunge Pools',
          ],
        ),
      ];
    } else if (locLower.contains('kerala') ||
        locLower.contains('alleppey') ||
        locLower.contains('kumarakom')) {
      return [
        DestinationVenue(
          id: 401,
          name: 'Kumarakom Lake Resort',
          category: '5-Star Heritage Lake Resort',
          location: 'Vembanad Lake, Kumarakom, Kerala',
          rating: 4.9,
          totalReviews: 4950,
          startingPrice: 115000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTbMDQVOrAPeZJf0vlTxACaNP8HuIXsYUKCRIXdsuMJSA&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQyn_be8LNSe1iCriYFOaiHcRDGdhB1Lm2WpXrtuppUdw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ5GKy-DX23n8oRYtiAA-PtXuHCcYGc1upYF2QGJh0Psw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3TUkTatkni9An3rAfvUjCJMQxYEgu1PT9C7NsO76myg&s',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSLA637eqkT1HM3bBXAoZ3dxZRn2ls43LZF3hTzxrwYPg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQjqIHg4iPmt4CfiCxkChio7wk5NUb54GpYkWWbOUQR9Q&s=10',
          ],
          description:
              'Award-winning heritage backwater resort on Vembanad Lake featuring traditional Kerala Manas architecture, meandering pool villas, and houseboat mandap arrivals.',
          amenities: [
            'Vembanad Lake Frontage',
            'Meandering Pool Villas',
            'Houseboat Bride Arrival',
            'Traditional Sadya Dining',
          ],
        ),
        DestinationVenue(
          id: 402,
          name: 'Taj Kumarakom Resort & Spa',
          category: '140-Year Heritage Lagoon Resort',
          location: 'Kumarakom Backwaters, Kottayam, Kerala',
          rating: 4.8,
          totalReviews: 3200,
          startingPrice: 105000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRYZzYIYmZUj5bHAqpBX1u_av22s4Zuaj5_XjiL4zYmZw&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT9z3Grbgx-J4De4YthAdTaqsYJR61ndG5x6ril8jTOcA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTfjv-P-axMf0d2ekxlCW_8sIM5ClQesdewjqTSYmKmig&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSrQA7MzOtR2JqVnLpYIktKiwW-uxPlPgvhx5NrpsA2qA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTXUODGYG_gyqRgbLUs9bjUT6_EM32O3C4RV6MNByDx1w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT7jYN35Zxr71a3kj3XLjjx3OjDl0c5Z1TevKvPcah_yQ&s=10',
          ],
          description:
              '140-year-old Baker’s Bungalow heritage resort set around bird sanctuary lagoons with lush coconut grove lawns.',
          amenities: [
            '140-Year Colonial Bungalow',
            'Bird Sanctuary Lagoon',
            'Taj Jiva Spa',
            'Chenda Melam Welcome',
          ],
        ),
        DestinationVenue(
          id: 403,
          name: 'The Zuri Kumarakom, Kerala Resort & Spa',
          category: '5-Star Lagoon & Lake Resort',
          location: 'Karabypadam, Kumarakom, Kerala',
          rating: 4.8,
          totalReviews: 3800,
          startingPrice: 98000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRvmlLuvqDqo4T47lHIveT-OZ0pIuwOp7UbT7LjO48VAQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSiE2w6K7jqRfFGncVcyhkse5dPFgadKwljC4-BUYs56g&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSxqcryHKgT_9G_5hTQkUxWZ5JKQEhebTl2RMRYGc8pvg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRTyC5_U8fLVbjw9nSkFnjUEuwWUivkrlXwzv3GV4Tv1w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQKNl97bZhP36CTbpuzdvv9L0dloCzR_UiDaORvGmU4KA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTXVGMsjPN7tYFm2EDsc4T2txux3nti8p5bwowcTKNBog&s=10',
          ],
          description:
              'Sprawling 18-acre luxury resort on Vembanad Lake with private lagoon island mandaps and Maya Spa sanctuary.',
          amenities: [
            'Private Lagoon Island',
            'Vembanad Lake Lawn',
            'Maya Spa Sanctuary',
            'Infinity Pool Deck',
          ],
        ),
        DestinationVenue(
          id: 404,
          name: 'Ramada by Wyndham Alleppey',
          category: '5-Star Backwater City Resort',
          location: 'Punnamada, Alleppey, Kerala',
          rating: 4.7,
          totalReviews: 2900,
          startingPrice: 85000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ4bUbNw4jVE-fiongaX03WPfALSPbVjnhKoP7VcLm-uQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQqV-YtKA4YnX5LQULlKt6v7eOM21ez-mDzsWOQ6lsaqg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT6EmBxonGqG4Gpb4NNXrN54vWCy_xXCXNNA8z-d7GvCg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQqV-YtKA4YnX5LQULlKt6v7eOM21ez-mDzsWOQ6lsaqg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ13AximrWDlm6RlCYnisP2o3auZ_9JRM5OAsGGWBtQ2w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQMPtnV9N3wFx-YtFcfQjg4vT8_6uRUUJe8fKjPQQLGRA&s=10',
          ],
          description:
              'Premier backwater resort overlooking Punnamada Lake, adjacent to Nehru Trophy houseboat boarding points.',
          amenities: [
            'Punnamada Lake View',
            'Houseboat Terminal',
            'Rooftop Poolside Deck',
            'Multi-Cuisine Banquet',
          ],
        ),
        DestinationVenue(
          id: 405,
          name: 'The Leela Kovalam, A Raviz Hotel',
          category: '5-Star Cliff-Top Beach Resort',
          location: 'Kovalam Beach, Thiruvananthapuram, Kerala',
          rating: 4.9,
          totalReviews: 5200,
          startingPrice: 120000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRM2dxbGrQZVFa7KubGaWv0Xpi0WvMsuptWpwOKGUG54A&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQn8BMN43K1F5DYZoPvWwYGAFwX9a1LMjGmZ9kWURyhog&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSAT0zPVZIOWDIj-OBEjAsk6roh-ogWCfw-_HRmOuhG_w&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQoCU7aarU4urwu1uQzCxa-4-ty-zCu2DA9x_6tIRSJGQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTrSz89cE25-mrknq0uKEzaNYpIeOuwYJOIqucygGb6jg&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSUrqSkK-57HqmXOyy7PuN1oA-6xt9jG6eGhWavAWA2lQ&s=10',
          ],
          description:
              'India’s premier cliff-top luxury resort overlooking Arabian Sea with infinity pool sunset mandaps and private beach access.',
          amenities: [
            'Cliff-Top Ocean View',
            'Private Beach Access',
            'Infinity Pool Mandap',
            'Royal Club Service',
          ],
        ),
        DestinationVenue(
          id: 410,
          name: 'Nattika Beach Ayurveda Resort',
          category: '5-Star Palm Grove Beach Resort',
          location: 'Nattika Beach, Thrissur, Kerala',
          rating: 4.8,
          totalReviews: 2150,
          startingPrice: 89000.0,
          imageUrl:
              'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS8ct8mY3b3P6r405Xs6IyJyoLBqUGxGJcQFnOEzYjnDQ&s=10',
          galleryImages: [
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT6QZ2zzVdtk6XzdyCp9ggdq8AK43evcTSnOBn2DfosKw&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT3YWJl8NMxndoqaMeQmEseYK5K04UUMMV__niiNRpSuA&s=10',
            'hhttps://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcToEe2OYeWkUqvKGrotgN2LdBeKUhbsCMsClRR_WnJNCA&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ8ge5zgY62ipu__R9-JBBtsKa4XZ-68DLk_rKVkLQ6sQ&s=10',
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLmotGF0sodWNT4b_y70Ct9ynLctdCnwGUo10wNbm6Vw&s=10',
          ],
          description:
              'Serene beach resort set on 16 acres of lush coconut groves directly fronting Arabian Sea with authentic Ayurveda sanctuaries.',
          amenities: [
            '16-Acre Palm Grove',
            'Arabian Sea Frontage',
            'Ayurveda & Yoga Sanctuary',
            'Beach Sunset Altar',
          ],
        ),
      ];
    }

    return [];
  }
}
