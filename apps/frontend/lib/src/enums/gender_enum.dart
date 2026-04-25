enum Gender {
  male('Male', 'man'),
  female('Female', 'woman'),
  other('Other', 'both');

  const Gender(this.label, this.value);

  final String label;
  final String value;
}
