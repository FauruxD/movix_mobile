import 'package:dio/dio.dart';

String apiErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;

    if (data is Map && data['message'] != null) {
      final details = _formatValidationErrors(data['errors']);
      if (details.isNotEmpty) {
        return '${data['message']}\n$details';
      }

      return '${data['message']}';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Koneksi ke server terlalu lama.';
    }

    if (error.type == DioExceptionType.connectionError) {
      return 'Tidak dapat terhubung ke server CI4.';
    }
  }

  return '$error';
}

String _formatValidationErrors(Object? errors) {
  if (errors is! Map || errors.isEmpty) return '';

  return errors.entries
      .map((entry) {
        final value = entry.value;
        if (value is Iterable) {
          return value.map((item) => '$item').join(', ');
        }
        return '$value';
      })
      .where((item) => item.trim().isNotEmpty)
      .join('\n');
}
