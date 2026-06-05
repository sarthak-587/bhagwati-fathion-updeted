import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/production.dart';
import '../models/worker.dart';

class ApiService {
  static final String _baseUrl = Config.baseUrl;

  // Fetch dashboard statistics
  static Future<Map<String, dynamic>> getDashboardStats(String date) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/production/dashboard?date=$date'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load dashboard stats: ${response.reasonPhrase}');
    }
  }

  // Fetch production records with pagination and filters
  static Future<Map<String, dynamic>> getProductions({
    int page = 1,
    int limit = 10,
    String? operatorName,
    String? shift,
    String? date,
  }) async {
    String query = 'page=$page&limit=$limit';
    if (operatorName != null && operatorName.isNotEmpty) {
      query += '&operator_name=${Uri.encodeComponent(operatorName)}';
    }
    if (shift != null && shift.isNotEmpty) {
      query += '&shift=${Uri.encodeComponent(shift)}';
    }
    if (date != null && date.isNotEmpty) {
      query += '&date=$date';
    }

    final response = await http.get(Uri.parse('$_baseUrl/api/production?$query'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = data['items'] as List? ?? [];
      final List<ProductionModel> items =
          list.map((item) => ProductionModel.fromJson(item)).toList();

      return {
        'items': items,
        'total_count': data['total_count'] ?? 0,
        'page': data['page'] ?? 1,
        'limit': data['limit'] ?? 10,
        'total_pages': data['total_pages'] ?? 1,
      };
    } else {
      throw Exception('Failed to load production entries: ${response.reasonPhrase}');
    }
  }

  // Get single production entry by ID
  static Future<ProductionModel> getProductionById(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/api/production/$id'));

    if (response.statusCode == 200) {
      return ProductionModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load production details: ${response.reasonPhrase}');
    }
  }

  // Create a production entry
  static Future<ProductionModel> createProduction(ProductionModel model) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/production'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(model.toJson()),
    );

    if (response.statusCode == 201) {
      return ProductionModel.fromJson(json.decode(response.body));
    } else {
      final err = json.decode(response.body);
      throw Exception(err['detail'] ?? 'Failed to create production entry.');
    }
  }

  // Update a production entry
  static Future<ProductionModel> updateProduction(String id, ProductionModel model) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/api/production/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(model.toJson()),
    );

    if (response.statusCode == 200) {
      return ProductionModel.fromJson(json.decode(response.body));
    } else {
      final err = json.decode(response.body);
      throw Exception(err['detail'] ?? 'Failed to update production entry.');
    }
  }

  // Delete a production entry
  static Future<void> deleteProduction(String id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/api/production/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete production entry: ${response.reasonPhrase}');
    }
  }

  // Fetch all workers
  static Future<List<WorkerModel>> getWorkers() async {
    final response = await http.get(Uri.parse('$_baseUrl/api/workers'));

    if (response.statusCode == 200) {
      final List list = json.decode(response.body) as List? ?? [];
      return list.map((item) => WorkerModel.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load workers list: ${response.reasonPhrase}');
    }
  }

  // Create a worker
  static Future<WorkerModel> createWorker(String name) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/workers'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'name': name}),
    );

    if (response.statusCode == 201) {
      return WorkerModel.fromJson(json.decode(response.body));
    } else {
      final err = json.decode(response.body);
      throw Exception(err['detail'] ?? 'Failed to add operator.');
    }
  }

  // Delete a worker
  static Future<void> deleteWorker(String id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/api/workers/$id'));

    if (response.statusCode != 200) {
      throw Exception('Failed to delete worker: ${response.reasonPhrase}');
    }
  }
}
