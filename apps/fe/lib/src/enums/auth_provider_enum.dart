enum AuthProvider {
  local('local'),
  google('google'),
  apple('apple');

  const AuthProvider(this.name);

  final String name;
}
