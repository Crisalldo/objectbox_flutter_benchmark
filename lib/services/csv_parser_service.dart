import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import '../models/customer.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';

class CsvParserService {
  // Singleton pattern
  static final CsvParserService _instance = CsvParserService._internal();
  factory CsvParserService() => _instance;
  CsvParserService._internal();

  /// Parse customers CSV file from assets
  /// Returns list of Customer objects
  Future<List<Customer>> parseCustomersCsv() async {
    try {
      Logger.info('Starting to parse customers CSV');

      // Load CSV file from assets
      final csvString = await rootBundle.loadString(AppConstants.customersCsvPath);

      // Parse CSV using csv package (handles quoted fields correctly)
      final List<List<dynamic>> csvTable = const CsvToListConverter().convert(
        csvString,
        eol: '\n',
        fieldDelimiter: ',',
        textDelimiter: '"',
        textEndDelimiter: '"',
      );

      if (csvTable.isEmpty) {
        throw Exception('CSV file is empty');
      }

      // Skip header row (first row)
      final dataRows = csvTable.skip(1);

      final List<Customer> customers = [];
      int rowNumber = 2; // Start at 2 (1 is header, 2 is first data row)

      for (final row in dataRows) {
        try {
          // Convert dynamic list to string list
          final stringRow = row.map((e) => e.toString()).toList();

          // Create Customer from CSV row
          final customer = Customer.fromCsv(stringRow);
          customers.add(customer);
        } catch (e) {
          Logger.warning(
            'Failed to parse CSV row $rowNumber: $e',
            name: 'CsvParser',
          );
          // Continue parsing other rows
        }

        rowNumber++;
      }

      Logger.info(
        'Successfully parsed ${customers.length} customers from CSV',
      );

      return customers;
    } catch (e, stackTrace) {
      Logger.error(
        'Failed to parse customers CSV',
        error: e,
        stackTrace: stackTrace,
        name: 'CsvParser',
      );
      rethrow;
    }
  }

  /// Parse a subset of customers (for testing or smaller datasets)
  Future<List<Customer>> parseCustomersCsvSubset(int limit) async {
    final allCustomers = await parseCustomersCsv();
    return allCustomers.take(limit).toList();
  }

  /// Get customer count without loading all data
  Future<int> getCustomerCount() async {
    try {
      final csvString = await rootBundle.loadString(AppConstants.customersCsvPath);
      final lines = csvString.split('\n');
      // Subtract 1 for header row, and filter out empty lines
      return lines.where((line) => line.trim().isNotEmpty).length - 1;
    } catch (e) {
      Logger.error('Failed to get customer count', error: e);
      return 0;
    }
  }
}
