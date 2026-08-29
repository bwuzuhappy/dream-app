import 'package:flutter/material.dart';

/// Type of an opportunity.
enum OpportunityType {
  scholarship('Scholarship', Icons.card_giftcard_outlined),
  course('Course', Icons.menu_book_outlined),
  internship('Internship', Icons.work_outline),
  job('Job', Icons.badge_outlined),
  competition('Competition', Icons.emoji_events_outlined),
  volunteering('Volunteering', Icons.volunteer_activism_outlined),
  mentorship('Mentorship', Icons.support_agent),
  program('Program', Icons.flag_outlined);

  const OpportunityType(this.label, this.icon);

  final String label;
  final IconData icon;

  static OpportunityType? fromLabel(String? label) {
    for (final type in values) {
      if (type.label == label) return type;
    }
    return null;
  }
}

/// A scholarship, course, internship, job, competition or program a young
/// person could pursue to progress toward their dream.
///
/// Database/API-ready. No external links are baked in for this first batch.
class Opportunity {
  Opportunity({
    required this.id,
    required this.title,
    required this.organization,
    required this.type,
    this.location,
    this.description,
    this.deadline,
    this.url,
    this.category,
    this.eligibility,
  });

  final String id;
  final String title;
  final String organization;
  final OpportunityType type;
  final String? location;
  final String? description;
  final DateTime? deadline;
  final String? url;
  final String? category;
  final String? eligibility;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'type': type.label,
      'location': location,
      'description': description,
      'deadline': deadline?.toIso8601String(),
      'url': url,
      'category': category,
      'eligibility': eligibility,
    };
  }

  factory Opportunity.fromJson(Map<String, dynamic> json) {
    return Opportunity(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      organization: json['organization'] as String? ?? '',
      type:
          OpportunityType.fromLabel(json['type'] as String?) ??
          OpportunityType.program,
      location: json['location'] as String?,
      description: json['description'] as String?,
      deadline: json['deadline'] != null
          ? DateTime.tryParse(json['deadline'] as String)
          : null,
      url: json['url'] as String?,
      category: json['category'] as String?,
      eligibility: json['eligibility'] as String?,
    );
  }
}
