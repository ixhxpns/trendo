enum DressCode {
  casual('Casual'),
  smartCasual('Smart casual'),
  businessCasual('Business casual'),
  formal('Formal'),
  blackTie('Black tie');

  const DressCode(this.name);
  final String name;
}