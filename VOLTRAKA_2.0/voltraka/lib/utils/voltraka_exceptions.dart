class VoltrakaException implements Exception { final String message; VoltrakaException(this.message); @override String toString() => message; }
class ValidationException extends VoltrakaException { ValidationException(super.message); }
class ReportNotFoundException extends VoltrakaException { ReportNotFoundException(super.message); }
class InvalidReportActionException extends VoltrakaException { InvalidReportActionException(super.message); }
class StorageException extends VoltrakaException { StorageException(super.message); }
