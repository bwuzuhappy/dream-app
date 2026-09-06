import 'package:flutter/material.dart';

/// Status of a user's application to a single opportunity.
enum ApplicationStatus {
  interested('Interested', Icons.favorite_border),
  preparing('Preparing', Icons.edit_outlined),
  applied('Applied', Icons.send_outlined),
  accepted('Accepted', Icons.check_circle_outline),
  rejected('Rejected', Icons.cancel_outlined),
  withdrawn('Withdrawn', Icons.undo);

  const ApplicationStatus(this.label, this.icon);

  final String label;
  final IconData icon;

  static ApplicationStatus? fromLabel(String? label) {
    for (final status in values) {
      if (status.label == label) return status;
    }
    return null;
  }
}

/// A lightweight, local record of a user's pursuit of an opportunity.
///
/// The user must always explicitly choose the status — nothing is ever marked
/// "Applied" automatically.
class OpportunityApplication {
  OpportunityApplication({
    required this.id,
    required this.opportunityId,
    this.status = ApplicationStatus.interested,
    this.notes = '',
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String opportunityId;
  ApplicationStatus status;
  String notes;
  final DateTime createdAt;
  DateTime? updatedAt;

  OpportunityApplication copyWith({
    ApplicationStatus? status,
    String? notes,
    DateTime? updatedAt,
  }) {
    return OpportunityApplication(
      id: id,
      opportunityId: opportunityId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'opportunityId': opportunityId,
      'status': status.label,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory OpportunityApplication.fromJson(Map<String, dynamic> json) {
    return OpportunityApplication(
      id: json['id'] as String,
      opportunityId: json['opportunityId'] as String? ?? '',
      status:
          ApplicationStatus.fromLabel(json['status'] as String?) ??
          ApplicationStatus.interested,
      notes: json['notes'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }
}
