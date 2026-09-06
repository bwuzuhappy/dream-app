import 'package:flutter/material.dart';

import 'enums.dart';

/// Type of an opportunity.
enum OpportunityType {
  scholarship('Scholarship', Icons.card_giftcard_outlined),
  course('Course', Icons.menu_book_outlined),
  internship('Internship', Icons.work_outline),
  job('Job', Icons.badge_outlined),
  competition('Competition', Icons.emoji_events_outlined),
  volunteering('Volunteering', Icons.volunteer_activism_outlined),
  mentorship('Mentorship', Icons.support_agent),
  program('Program', Icons.flag_outlined),
  fellowship('Fellowship', Icons.military_tech_outlined),
  grant('Grant', Icons.request_quote_outlined),
  apprenticeship('Apprenticeship', Icons.handyman_outlined);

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

/// Calculated status of an opportunity, based primarily on its dates. Never
/// labelled "Open" purely by hand if the deadline has passed.
enum OpportunityStatus {
  open('Open'),
  closingSoon('Closing Soon'),
  closed('Closed'),
  upcoming('Upcoming'),
  unknown('Unknown');

  const OpportunityStatus(this.label);

  final String label;

  static OpportunityStatus? fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return null;
  }
}

/// How an opportunity is funded. Funding details always come from the data —
/// a scholarship is never assumed to be fully funded.
enum FundingType {
  fullyFunded('Fully funded'),
  partiallyFunded('Partially funded'),
  fundingAvailable('Funding available'),
  unfunded('Unfunded'),
  unknown('Not specified');

  const FundingType(this.label);

  final String label;

  static FundingType? fromLabel(String? label) {
    for (final funding in values) {
      if (funding.label == label) return funding;
    }
    return null;
  }
}

/// Verification state prepared for future real data. Never shown as
/// "Verified" in the UI unless the data genuinely supports it.
enum VerificationStatus {
  verified('Verified'),
  needsReview('Needs Review'),
  expired('Expired'),
  unknown('Unknown');

  const VerificationStatus(this.label);

  final String label;

  static VerificationStatus? fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return null;
  }
}

/// Sort order for opportunity listings.
enum OpportunitySort {
  recommended('Recommended'),
  deadline('Deadline soon'),
  newest('Newest'),
  alphabetical('Alphabetical');

  const OpportunitySort(this.label);

  final String label;

  static OpportunitySort? fromLabel(String? label) {
    for (final sort in values) {
      if (sort.label == label) return sort;
    }
    return null;
  }
}

/// A scholarship, course, internship, job, competition or program a young
/// person could pursue to progress toward their dream.
///
/// Database/API-ready. Fields that are not always applicable are nullable. The
/// `source` / `lastVerifiedAt` / `verificationStatus` fields prepare for a
/// future real aggregation pipeline but are not surfaced as verified in the UI
/// merely because they exist.
class Opportunity {
  Opportunity({
    required this.id,
    required this.title,
    required this.organization,
    required this.type,
    this.description,
    this.category,
    this.field,
    this.location,
    this.country,
    this.isRemote = false,
    this.isInternational = false,
    this.deadline,
    this.startDate,
    this.endDate,
    this.url,
    this.isFree = false,
    this.funding,
    this.eligibility,
    this.educationLevels = const <EducationLevel>[],
    this.minimumAge,
    this.maximumAge,
    this.skills = const <String>[],
    this.tags = const <String>[],
    this.source,
    this.lastVerifiedAt,
    this.verificationStatus = VerificationStatus.unknown,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String organization;
  final OpportunityType type;
  final String? description;
  final String? category;
  final String? field;
  final String? location;
  final String? country;
  final bool isRemote;
  final bool isInternational;
  final DateTime? deadline;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? url;
  final bool isFree;
  final FundingType? funding;
  final String? eligibility;
  final List<EducationLevel> educationLevels;
  final int? minimumAge;
  final int? maximumAge;
  final List<String> skills;
  final List<String> tags;
  final String? source;
  final DateTime? lastVerifiedAt;
  final VerificationStatus verificationStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Whether this opportunity has a real, verified link. Sample records have
  /// none, so the UI shows a placeholder instead of a broken link.
  bool get hasUrl => url != null && url!.isNotEmpty;

  /// The country if this is a national/local record, otherwise "International"
  /// when the record is explicitly international. Falls back to blank.
  String get displayCountry => country ?? (isInternational ? 'International' : '');

  /// Calculated status from dates.
  ///
  /// - No deadline and no start date -> unknown
  /// - Deadline passed -> closed
  /// - Deadline within the closing window -> closingSoon
   OpportunityStatus get status {
    final now = DateTime.now();
    return statusAt(now);
  }

  OpportunityStatus statusAt(DateTime now) {
    final deadline = this.deadline;
    if (deadline == null) {
      final start = startDate;
      if (start != null && start.isAfter(now)) return OpportunityStatus.upcoming;
      return OpportunityStatus.unknown;
    }
    if (deadline.isBefore(now)) return OpportunityStatus.closed;
    // Closing soon if within 7 days of the deadline.
    final days = deadline.difference(now).inDays;
    if (days <= 7) return OpportunityStatus.closingSoon;
    final start = startDate;
    if (start != null && start.isAfter(now)) return OpportunityStatus.upcoming;
    return OpportunityStatus.open;
  }

  Opportunity copyWith({
    String? title,
    String? organization,
    OpportunityType? type,
    String? description,
    String? category,
    String? field,
    String? location,
    String? country,
    bool? isRemote,
    bool? isInternational,
    DateTime? deadline,
    bool clearDeadline = false,
    DateTime? startDate,
    DateTime? endDate,
    String? url,
    bool? isFree,
    FundingType? funding,
    String? eligibility,
    List<EducationLevel>? educationLevels,
    int? minimumAge,
    int? maximumAge,
    List<String>? skills,
    List<String>? tags,
    String? source,
    DateTime? lastVerifiedAt,
    VerificationStatus? verificationStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Opportunity(
      id: id,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      type: type ?? this.type,
      description: description ?? this.description,
      category: category ?? this.category,
      field: field ?? this.field,
      location: location ?? this.location,
      country: country ?? this.country,
      isRemote: isRemote ?? this.isRemote,
      isInternational: isInternational ?? this.isInternational,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      url: url ?? this.url,
      isFree: isFree ?? this.isFree,
      funding: funding ?? this.funding,
      eligibility: eligibility ?? this.eligibility,
      educationLevels: educationLevels ?? this.educationLevels,
      minimumAge: minimumAge ?? this.minimumAge,
      maximumAge: maximumAge ?? this.maximumAge,
      skills: skills ?? this.skills,
      tags: tags ?? this.tags,
      source: source ?? this.source,
      lastVerifiedAt: lastVerifiedAt ?? this.lastVerifiedAt,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'type': type.label,
      'description': description,
      'category': category,
      'field': field,
      'location': location,
      'country': country,
      'isRemote': isRemote,
      'isInternational': isInternational,
      'deadline': deadline?.toIso8601String(),
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'url': url,
      'isFree': isFree,
      'funding': funding?.label,
      'eligibility': eligibility,
      'educationLevels': educationLevels.map((e) => e.label).toList(),
      'minimumAge': minimumAge,
      'maximumAge': maximumAge,
      'skills': skills,
      'tags': tags,
      'source': source,
      'lastVerifiedAt': lastVerifiedAt?.toIso8601String(),
      'verificationStatus': verificationStatus.label,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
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
      description: json['description'] as String?,
      category: json['category'] as String?,
      field: json['field'] as String?,
      location: json['location'] as String?,
      country: json['country'] as String?,
      isRemote: json['isRemote'] as bool? ?? false,
      isInternational: json['isInternational'] as bool? ?? false,
      deadline: json['deadline'] != null
          ? DateTime.tryParse(json['deadline'] as String)
          : null,
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'] as String)
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'] as String)
          : null,
      url: json['url'] as String?,
      isFree: json['isFree'] as bool? ?? false,
      funding: FundingType.fromLabel(json['funding'] as String?),
      eligibility: json['eligibility'] as String?,
      educationLevels: (json['educationLevels'] as List<dynamic>? ?? const [])
          .map((e) => EducationLevel.fromLabel(e as String?))
          .whereType<EducationLevel>()
          .toList(),
      minimumAge: json['minimumAge'] as int?,
      maximumAge: json['maximumAge'] as int?,
      skills: (json['skills'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      source: json['source'] as String?,
      lastVerifiedAt: json['lastVerifiedAt'] != null
          ? DateTime.tryParse(json['lastVerifiedAt'] as String)
          : null,
      verificationStatus: VerificationStatus.fromLabel(
            json['verificationStatus'] as String?,
          ) ??
          VerificationStatus.unknown,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }
}
