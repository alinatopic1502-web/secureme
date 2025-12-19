import 'package:flutter/material.dart';

class SafetyTipsScreen extends StatelessWidget {
  const SafetyTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final safetyCategories = _getSafetyCategories();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F2),
      appBar: AppBar(
        title: const Text(
          'Safety Tips',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFFFF9AA2),
        elevation: 0,
      ),
      body: safetyCategories.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No safety information available.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  ...safetyCategories.map((category) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildSafetyCard(context, category),
                      )),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  Widget _buildSafetyCard(BuildContext context, SafetyCategory category) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: () => _showSafetyDetails(context, category),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  category.icon,
                  color: category.color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      category.summary,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _showSafetyDetails(BuildContext context, SafetyCategory category) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafetyDetailsSheet(category: category),
    );
  }

  List<SafetyCategory> _getSafetyCategories() {
    return [
      SafetyCategory(
        title: 'Earthquake Safety',
        summary: 'Learn how to stay safe during earthquakes and what to do before, during, and after.',
        icon: Icons.warning_amber_rounded,
        color: Colors.orange,
        fullInstructions: '''Earthquake Safety Guidelines

Before an Earthquake:
• Secure heavy furniture and appliances to walls
• Keep emergency supplies ready (water, food, flashlight, first aid)
• Identify safe spots in each room (under sturdy tables, away from windows)
• Practice "Drop, Cover, and Hold On" with family members

During an Earthquake:
• DROP to your hands and knees
• COVER your head and neck with your arms
• HOLD ON to any sturdy furniture until shaking stops
• Stay away from windows, glass, and heavy objects
• If outdoors, move to an open area away from buildings
• If in a vehicle, pull over and stay inside

After an Earthquake:
• Check yourself and others for injuries
• Be prepared for aftershocks
• Check for gas leaks and turn off gas if needed
• Avoid damaged buildings
• Listen to emergency broadcasts for updates''',
        dos: [
          'Drop, cover, and hold on during shaking',
          'Stay indoors until shaking stops',
          'Check for injuries after the earthquake',
          'Be prepared for aftershocks',
          'Have an emergency kit ready',
        ],
        donts: [
          'Do not run outside during shaking',
          'Do not use elevators',
          'Do not stand near windows or glass',
          'Do not light matches or candles if you smell gas',
          'Do not enter damaged buildings',
        ],
      ),
      SafetyCategory(
        title: 'Fire Safety',
        summary: 'Essential fire prevention tips and what to do if a fire breaks out in your home.',
        icon: Icons.local_fire_department,
        color: Colors.red,
        fullInstructions: '''Fire Safety Guidelines

Prevention:
• Install smoke alarms on every floor and test them monthly
• Keep flammable items away from heat sources
• Never leave cooking unattended
• Keep matches and lighters out of children\'s reach
• Have fire extinguishers in kitchen and garage
• Create and practice a fire escape plan

If Fire Breaks Out:
• Alert everyone in the house immediately
• Call emergency services (911) right away
• If small fire, use fire extinguisher (PASS: Pull, Aim, Squeeze, Sweep)
• If fire is spreading, evacuate immediately
• Close doors behind you to slow fire spread
• Stay low to avoid smoke inhalation
• Feel doors before opening - if hot, use another exit

Escape Plan:
• Know two ways out of every room
• Designate a meeting point outside
• Practice the plan with family regularly
• Never go back inside for belongings
• Stop, drop, and roll if clothes catch fire''',
        dos: [
          'Install and test smoke alarms regularly',
          'Have a fire escape plan and practice it',
          'Stay low to avoid smoke',
          'Call emergency services immediately',
          'Use fire extinguisher for small fires',
        ],
        donts: [
          'Do not use elevators during a fire',
          'Do not go back inside for belongings',
          'Do not open hot doors',
          'Do not hide during a fire',
          'Do not use water on electrical or grease fires',
        ],
      ),
      SafetyCategory(
        title: 'Flood Safety',
        summary: 'Stay safe during floods with proper preparation and evacuation procedures.',
        icon: Icons.water_drop,
        color: Colors.blue,
        fullInstructions: '''Flood Safety Guidelines

Before a Flood:
• Know your area\'s flood risk
• Prepare an emergency kit with food, water, and supplies
• Move valuable items to higher ground
• Keep important documents in waterproof containers
• Have a family communication plan
• Listen to weather alerts and warnings

During a Flood:
• Evacuate immediately if authorities advise
• Move to higher ground - never stay in flood-prone areas
• Avoid walking or driving through floodwaters
• Turn off electricity at main breaker if water enters home
• Stay away from downed power lines
• Do not drink floodwater - it may be contaminated

After a Flood:
• Wait for authorities to declare area safe before returning
• Check for structural damage before entering buildings
• Be cautious of snakes and other animals in floodwaters
• Clean and disinfect everything that got wet
• Throw away food that came in contact with floodwater
• Document damage for insurance claims''',
        dos: [
          'Evacuate when authorities advise',
          'Move to higher ground immediately',
          'Turn off electricity if water enters home',
          'Stay informed with weather alerts',
          'Have emergency supplies ready',
        ],
        donts: [
          'Do not walk or drive through floodwaters',
          'Do not ignore evacuation orders',
          'Do not drink floodwater',
          'Do not touch electrical equipment if wet',
          'Do not return home until authorities say it\'s safe',
        ],
      ),
      SafetyCategory(
        title: 'Road Safety',
        summary: 'Important road safety tips for drivers, pedestrians, and cyclists.',
        icon: Icons.traffic,
        color: Colors.amber,
        fullInstructions: '''Road Safety Guidelines

For Drivers:
• Always wear seatbelts
• Follow speed limits and traffic rules
• Never drive under the influence of alcohol or drugs
• Avoid distractions (phone, eating while driving)
• Maintain safe distance from other vehicles
• Use turn signals and check mirrors before changing lanes
• Keep vehicle well-maintained (brakes, tires, lights)

For Pedestrians:
• Use crosswalks and pedestrian signals
• Look both ways before crossing
• Make eye contact with drivers
• Walk facing traffic if no sidewalk available
• Wear reflective clothing at night
• Avoid distractions like phones while walking

For Cyclists:
• Always wear a helmet
• Use hand signals for turns
• Ride in the same direction as traffic
• Use bike lanes when available
• Wear bright, visible clothing
• Check bike before riding (brakes, tires)''',
        dos: [
          'Wear seatbelts and helmets',
          'Follow traffic rules and speed limits',
          'Stay alert and avoid distractions',
          'Use crosswalks and pedestrian signals',
          'Maintain vehicles properly',
        ],
        donts: [
          'Do not drive under influence',
          'Do not use phone while driving or walking',
          'Do not jaywalk or ignore traffic signals',
          'Do not drive when tired or drowsy',
          'Do not ignore weather conditions',
        ],
      ),
      SafetyCategory(
        title: 'Home Safety',
        summary: 'Protect your home from gas leaks, electrical issues, and other hazards.',
        icon: Icons.home,
        color: Colors.green,
        fullInstructions: '''Home Safety Guidelines

Gas Leak Safety:
• Know the smell of natural gas (rotten egg smell)
• If you smell gas, leave immediately - do not use phones or switches
• Do not light matches or use electrical devices
• Open windows and doors if safe to do so
• Call gas company and emergency services from outside
• Have gas appliances inspected regularly

Electrical Safety:
• Do not overload electrical outlets
• Replace damaged cords immediately
• Keep electrical devices away from water
• Use GFCI outlets in bathrooms and kitchens
• Do not use appliances with wet hands
• Have electrical work done by licensed professionals
• Install smoke and carbon monoxide detectors

General Home Safety:
• Keep emergency numbers easily accessible
• Have fire extinguishers on each floor
• Keep first aid kit stocked and accessible
• Secure heavy furniture to prevent tipping
• Keep walkways clear of clutter
• Install proper lighting in hallways and stairs
• Lock doors and windows when away''',
        dos: [
          'Install smoke and CO detectors',
          'Have gas appliances inspected regularly',
          'Keep emergency numbers accessible',
          'Use GFCI outlets near water',
          'Maintain clear walkways',
        ],
        donts: [
          'Do not ignore gas smells',
          'Do not overload electrical outlets',
          'Do not use electrical devices near water',
          'Do not ignore damaged cords',
          'Do not attempt electrical repairs yourself',
        ],
      ),
      SafetyCategory(
        title: 'Personal Safety',
        summary: 'Basic self-protection tips to keep yourself safe in various situations.',
        icon: Icons.security,
        color: Colors.purple,
        fullInstructions: '''Personal Safety Guidelines

Awareness:
• Stay alert and aware of your surroundings
• Trust your instincts - if something feels wrong, it probably is
• Avoid isolated areas, especially at night
• Walk confidently and purposefully
• Keep valuables out of sight
• Share your location with trusted contacts when traveling

Self-Defense Basics:
• Learn basic self-defense techniques
• Carry a personal safety alarm or whistle
• Know how to use everyday items for self-defense
• Practice situational awareness
• Take self-defense classes if possible

When Walking:
• Walk in well-lit, populated areas
• Avoid shortcuts through isolated places
• Keep phone charged and accessible
• Let someone know your route and expected arrival
• Walk facing traffic if no sidewalk
• Keep keys ready before reaching your destination

Emergency Situations:
• If threatened, make noise and attract attention
• Run to a safe, public place if possible
• Call emergency services immediately
• Remember details about the situation
• Report incidents to authorities''',
        dos: [
          'Stay alert and aware of surroundings',
          'Trust your instincts',
          'Walk in well-lit, populated areas',
          'Share location with trusted contacts',
          'Carry a personal safety alarm',
        ],
        donts: [
          'Do not ignore your instincts',
          'Do not walk alone in isolated areas at night',
          'Do not display valuables openly',
          'Do not use phone while walking in unsafe areas',
          'Do not hesitate to call for help',
        ],
      ),
    ];
  }
}

// Safety Category Model
class SafetyCategory {
  final String title;
  final String summary;
  final IconData icon;
  final Color color;
  final String fullInstructions;
  final List<String> dos;
  final List<String> donts;

  SafetyCategory({
    required this.title,
    required this.summary,
    required this.icon,
    required this.color,
    required this.fullInstructions,
    required this.dos,
    required this.donts,
  });
}

// Safety Details Bottom Sheet
class SafetyDetailsSheet extends StatelessWidget {
  final SafetyCategory category;

  const SafetyDetailsSheet({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    category.icon,
                    color: category.color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    category.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Full Instructions
                  const Text(
                    'Safety Instructions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    category.fullInstructions,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[700],
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Do's Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700], size: 24),
                            const SizedBox(width: 8),
                            const Text(
                              'Do\'s',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...category.dos.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '✓ ',
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey[800],
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Don'ts Section
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.cancel, color: Colors.red[700], size: 24),
                            const SizedBox(width: 8),
                            const Text(
                              'Don\'ts',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...category.donts.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '✗ ',
                                    style: TextStyle(
                                      color: Colors.red[700],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.grey[800],
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}




