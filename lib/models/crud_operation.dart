import 'package:flutter/material.dart';
import '../config/theme.dart';

enum CrudOperation {
  create,
  read,
  update,
  delete,
}

extension CrudOperationExtension on CrudOperation {
  String get displayName {
    switch (this) {
      case CrudOperation.create:
        return 'CREATE';
      case CrudOperation.read:
        return 'READ';
      case CrudOperation.update:
        return 'UPDATE';
      case CrudOperation.delete:
        return 'DELETE';
    }
  }

  String get name {
    switch (this) {
      case CrudOperation.create:
        return 'create';
      case CrudOperation.read:
        return 'read';
      case CrudOperation.update:
        return 'update';
      case CrudOperation.delete:
        return 'delete';
    }
  }

  Color get color {
    switch (this) {
      case CrudOperation.create:
        return AppTheme.createOperationColor;
      case CrudOperation.read:
        return AppTheme.readOperationColor;
      case CrudOperation.update:
        return AppTheme.updateOperationColor;
      case CrudOperation.delete:
        return AppTheme.deleteOperationColor;
    }
  }

  IconData get icon {
    switch (this) {
      case CrudOperation.create:
        return Icons.add_circle;
      case CrudOperation.read:
        return Icons.search;
      case CrudOperation.update:
        return Icons.edit;
      case CrudOperation.delete:
        return Icons.delete;
    }
  }

  static CrudOperation fromString(String value) {
    switch (value.toLowerCase()) {
      case 'create':
        return CrudOperation.create;
      case 'read':
        return CrudOperation.read;
      case 'update':
        return CrudOperation.update;
      case 'delete':
        return CrudOperation.delete;
      default:
        throw ArgumentError('Invalid CRUD operation: $value');
    }
  }
}
