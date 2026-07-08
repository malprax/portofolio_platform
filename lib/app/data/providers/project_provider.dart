class ProjectProvider {
  Future<List<Map<String, dynamic>>> fetchProjects() async {
    // Untuk MVP awal, data masih dummy lokal.
    // Nanti method ini yang akan kita ganti ke PocketBase.
    await Future.delayed(const Duration(milliseconds: 300));

    return [
      {
        'id': '1',
        'title': 'Kavela',
        'slug': 'kavela',
        'subtitle': 'Interactive Spatial Platform',
        'description':
            'Interactive layout platform for property plot finder, tenant booking, exhibition maps, seat management, and visual spatial systems.',
        'technology': 'Flutter Web • GetX • PocketBase • Canvas Engine',
        'gallery': <String>[],
        'githubUrl': null,
        'demoUrl': null,
        'featured': true,
      },
      {
        'id': '2',
        'title': 'Haramain Platform',
        'slug': 'haramain-platform',
        'subtitle': 'Travel & Umrah Management Platform',
        'description':
            'White-label travel platform for Umrah agencies with package management, jamaah data, seat booking, itinerary, document checklist, and admin dashboard.',
        'technology': 'Flutter • GetX • PocketBase • Realtime Data',
        'gallery': <String>[],
        'githubUrl': null,
        'demoUrl': null,
        'featured': true,
      },
      {
        'id': '3',
        'title': 'Swarm Drone Research',
        'slug': 'swarm-drone-research',
        'subtitle': 'Robotics & Multi-Agent Systems',
        'description':
            'Research on coordinated swarm drone simulation for indoor search missions, including leader election, movement history, and mission analysis.',
        'technology': 'Python • ROS • OpenCV • Simulation',
        'gallery': <String>[],
        'githubUrl': null,
        'demoUrl': null,
        'featured': false,
      },
      {
        'id': '4',
        'title': 'Retail POS System',
        'slug': 'retail-pos-system',
        'subtitle': 'Point of Sale & Inventory',
        'description':
            'Flutter-based retail management system with cashier flow, menu management, transaction history, PDF reporting, and Bluetooth printing.',
        'technology': 'Flutter • GetX • Firebase • PDF • Bluetooth',
        'gallery': <String>[],
        'githubUrl': null,
        'demoUrl': null,
        'featured': false,
      },
    ];
  }
}
