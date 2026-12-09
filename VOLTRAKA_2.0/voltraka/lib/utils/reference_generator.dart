class ReferenceGenerator {
  int _nextNumber;
  ReferenceGenerator([this._nextNumber = 1]);
  String generate() { final year = DateTime.now().year; return 'VLT-$year-${(_nextNumber++).toString().padLeft(6, '0')}'; }
  int get nextNumber => _nextNumber;
  void restore(int value) { if (value > _nextNumber) _nextNumber = value; }
}
