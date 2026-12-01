class Province {
  const Province({
    required this.name,
    required this.sort,
    required this.cities,
  });

  final String name;
  final String sort;
  final List<City> cities;

  factory Province.fromJson(Map<String, dynamic> json) => Province(
    name: json['name'] as String,
    sort: json['sort'].toString(),
    cities: (json['cities'] as List<dynamic>)
        .map((item) => City.fromJson(item as Map<String, dynamic>))
        .toList(growable: false),
  );
}

class City {
  const City({required this.name, required this.sort});

  final String name;
  final String sort;

  factory City.fromJson(Map<String, dynamic> json) =>
      City(name: json['name'] as String, sort: json['sort'].toString());
}
