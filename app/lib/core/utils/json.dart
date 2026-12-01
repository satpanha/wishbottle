typedef Json = Map<String, dynamic>;

List<T> parseList<T>(Object? value, T Function(Json) parse) =>
    List<T>.unmodifiable((value as List).map((item) => parse(item as Json)));
