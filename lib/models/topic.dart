import 'package:flutter/material.dart';

class ScrumTopic {
  final String id;
  final String nameVi;
  final String nameEn;
  final String description;
  final IconData icon;
  final Color color;

  const ScrumTopic({
    required this.id,
    required this.nameVi,
    required this.nameEn,
    required this.description,
    required this.icon,
    required this.color,
  });

  static const List<ScrumTopic> defaultTopics = [
    ScrumTopic(
      id: 'Scrum Theory',
      nameVi: 'Scrum Theory & Values',
      nameEn: 'Empiricism & Core Values',
      description: 'Empiricism, 3 Pillars (Transparency, Inspection, Adaptation) & 5 Scrum Values',
      icon: Icons.lightbulb_outline_rounded,
      color: Color(0xFF2563EB), // Blue
    ),
    ScrumTopic(
      id: 'Scrum Roles',
      nameVi: 'Scrum Accountabilities',
      nameEn: 'Team Roles & Responsibilities',
      description: 'Scrum Master (True Leader), Product Owner (Value Maximizer), and Developers',
      icon: Icons.people_alt_outlined,
      color: Color(0xFF0D9488), // Teal
    ),
    ScrumTopic(
      id: 'Scrum Events',
      nameVi: 'Scrum Events & Timeboxes',
      nameEn: 'Sprint, Planning, Daily, Review, Retro',
      description: 'The Sprint, Sprint Planning, Daily Scrum (15m), Sprint Review, and Retrospective',
      icon: Icons.event_repeat_rounded,
      color: Color(0xFFEA580C), // Orange
    ),
    ScrumTopic(
      id: 'Scrum Artifacts',
      nameVi: 'Artifacts & Commitments',
      nameEn: 'Product Backlog, Sprint Backlog, Increment',
      description: 'Product Goal, Sprint Goal, and Definition of Done (DoD)',
      icon: Icons.inventory_2_outlined,
      color: Color(0xFF7C3AED), // Purple
    ),
  ];
}
