// lib/models/plan_model.dart
import 'dart:convert';

class PlanModel {
  final int id;
  final String slug;
  final String name;
  final String description;
  final int? maxAssets;
  final int? maxUsers;
  final List<String> features;

  PlanModel({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    this.maxAssets,
    this.maxUsers,
    required this.features,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'],
      slug: json['slug'],
      name: json['name'],
      description: json['description'],
      maxAssets: json['max_assets'],
      maxUsers: json['max_users'],
      features: List<String>.from(json['features'] is String 
          ? jsonDecode(json['features']) 
          : json['features']),
    );
  }
}