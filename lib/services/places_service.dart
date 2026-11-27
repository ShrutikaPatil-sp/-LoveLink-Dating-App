class PlacesService {
  static Future<List<String>> getNearbyPlaces(String type) async {
    await Future.delayed(const Duration(seconds: 1)); // simulate network delay
    switch (type.toLowerCase()) {
      case "movie":
        return ["Cineplex City Mall", "Galaxy Cinema", "MovieTown 3D"];
      case "cafe":
        return ["BrewLab Café", "Coffee Studio", "The Bean House"];
      case "dinner":
        return ["Olive Garden", "SkyView Restaurant", "Spice & Grill"];
      default:
        return ["No results found for $type"];
    }
  }
}
