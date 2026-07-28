
import 'package:flutter/foundation.dart';

class CourseComponent {
  String name;
  double weight; // Percentage (e.g., 20.0 for 20%)
  double? score; // Actual score achieved (0-100)
  
  CourseComponent({
    required this.name,
    required this.weight,
    this.score,
  });

  double get weightedScore => (score ?? 0) * (weight / 100);

  // Serialization
  Map<String, dynamic> toJson() => {
    'name': name,
    'weight': weight,
    'score': score,
  };

  factory CourseComponent.fromJson(Map<String, dynamic> json) {
    return CourseComponent(
      name: json['name'],
      weight: (json['weight'] as num).toDouble(),
      score: json['score'] != null ? (json['score'] as num).toDouble() : null,
    );
  }
}

class CourseGroup {
  String name; // e.g., "CLO 1" or "Midterm"
  double weight; // Total weight of this group 
  List<CourseComponent> components;
  bool isEnabled; // New: Toggles visibility/inclusion (like Go: tampil1, tampil2)

  CourseGroup({
    required this.name,
    this.weight = 0,
    required this.components,
    this.isEnabled = true,
  });

  double get totalWeightedScore {
    if (!isEnabled) return 0; // If disabled, contribute 0
    double total = 0;
    for (var comp in components) {
      if (comp.score != null) {
        total += comp.weightedScore;
      }
    }
    return total;
  }
  
  double get totalDefinedWeight {
    if (!isEnabled) return 0;
    double defined = 0;
    for (var comp in components) {
      if (comp.score != null) {
        defined += comp.weight;
      }
    }
    return defined;
  }

  double get currentPercentage {
    double defined = totalDefinedWeight;
    if (defined == 0) return 0;
    return (totalWeightedScore / defined) * 100;
  }

  // Serialization
  Map<String, dynamic> toJson() => {
    'name': name,
    'weight': weight,
    'isEnabled': isEnabled,
    'components': components.map((c) => c.toJson()).toList(),
  };

  factory CourseGroup.fromJson(Map<String, dynamic> json) {
    return CourseGroup(
      name: json['name'],
      weight: (json['weight'] as num).toDouble(),
      isEnabled: json['isEnabled'] ?? true,
      components: (json['components'] as List)
          .map((c) => CourseComponent.fromJson(c))
          .toList(),
    );
  }
}

class Course {
  String name;
  List<CourseGroup> groups;
  String? iconPath; 

  Course({
    required this.name,
    required this.groups,
    this.iconPath,
  });

  double get totalScore {
    double totalWeighted = 0;
    double totalDefined = 0;

    for (var group in groups) {
      if (group.isEnabled) {
        totalWeighted += group.totalWeightedScore;
        totalDefined += group.totalDefinedWeight;
      }
    }

    if (totalDefined == 0) return 0;

    return (totalWeighted / totalDefined) * 100; 
  }

  String get grade {
    double totalDefined = 0;
    for (var group in groups) {
      if (group.isEnabled) {
        totalDefined += group.totalDefinedWeight;
      }
    }
    
    if (totalDefined == 0) return "N/A";

    double s = totalScore;
    if (s > 85) return "A";
    if (s > 75) return "AB";
    if (s > 65) return "B"; 
    if (s > 60) return "BC";
    if (s > 50) return "C";
    if (s > 40) return "D";
    return "E";
  }

  double get maxPossibleScore {
    double totalTotalWeight = 0; 
    
     for (var group in groups) {
      if (group.isEnabled) {
         totalTotalWeight += group.weight;
      }
    }
    
    if (totalTotalWeight == 0) return 100.0; 
    
    double lostPoints = 0;
    for(var g in groups) {
      if(g.isEnabled) {
        for(var c in g.components) {
          if(c.score != null) {
            lostPoints += (c.weight - c.weightedScore);
          }
        }
      }
    }
    
    return totalTotalWeight - lostPoints;
  }

  // Serialization
  Map<String, dynamic> toJson() => {
    'name': name,
    'iconPath': iconPath,
    'groups': groups.map((g) => g.toJson()).toList(),
  };

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      name: json['name'],
      iconPath: json['iconPath'],
      groups: (json['groups'] as List)
          .map((g) => CourseGroup.fromJson(g))
          .toList(),
    );
  }
}
