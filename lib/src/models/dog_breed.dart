class DogBreed {
  const DogBreed({
    required this.name,
    required this.imageLink,
    required this.goodWithChildren,
    required this.goodWithOtherDogs,
    required this.goodWithStrangers,
    required this.shedding,
    required this.grooming,
    required this.drooling,
    required this.coatLength,
    required this.playfulness,
    required this.protectiveness,
    required this.trainability,
    required this.energy,
    required this.barking,
    this.minLifeExpectancy,
    this.maxLifeExpectancy,
    this.minHeightMale,
    this.maxHeightMale,
    this.minHeightFemale,
    this.maxHeightFemale,
    this.minWeightMale,
    this.maxWeightMale,
    this.minWeightFemale,
    this.maxWeightFemale,
  });

  final String name;
  final String imageLink;
  final int goodWithChildren;
  final int goodWithOtherDogs;
  final int goodWithStrangers;
  final int shedding;
  final int grooming;
  final int drooling;
  final int coatLength;
  final int playfulness;
  final int protectiveness;
  final int trainability;
  final int energy;
  final int barking;

  final int? minLifeExpectancy;
  final int? maxLifeExpectancy;

  final int? minHeightMale;
  final int? maxHeightMale;
  final int? minHeightFemale;
  final int? maxHeightFemale;

  final int? minWeightMale;
  final int? maxWeightMale;
  final int? minWeightFemale;
  final int? maxWeightFemale;

  factory DogBreed.fromJson(Map<String, dynamic> json) {
    // Some fields could be missing depending on the response; keep parsing tolerant.
    int readInt(String key) {
      final v = json[key];
      if (v is int) return v;
      if (v is num) return v.toInt();
      return 0;
    }

    String readString(String key) {
      final v = json[key];
      if (v is String) return v;
      return '';
    }

    int? readNullableInt(String key) {
      final v = json[key];
      if (v is int) return v;
      if (v is num) return v.toInt();
      return null;
    }

    return DogBreed(
      name: readString('name'),
      imageLink: readString('image_link'),
      goodWithChildren: readInt('good_with_children'),
      goodWithOtherDogs: readInt('good_with_other_dogs'),
      goodWithStrangers: readInt('good_with_strangers'),
      shedding: readInt('shedding'),
      grooming: readInt('grooming'),
      drooling: readInt('drooling'),
      coatLength: readInt('coat_length'),
      playfulness: readInt('playfulness'),
      protectiveness: readInt('protectiveness'),
      trainability: readInt('trainability'),
      energy: readInt('energy'),
      barking: readInt('barking'),
      minLifeExpectancy: readNullableInt('min_life_expectancy'),
      maxLifeExpectancy: readNullableInt('max_life_expectancy'),
      minHeightMale: readNullableInt('min_height_male'),
      maxHeightMale: readNullableInt('max_height_male'),
      minHeightFemale: readNullableInt('min_height_female'),
      maxHeightFemale: readNullableInt('max_height_female'),
      minWeightMale: readNullableInt('min_weight_male'),
      maxWeightMale: readNullableInt('max_weight_male'),
      minWeightFemale: readNullableInt('min_weight_female'),
      maxWeightFemale: readNullableInt('max_weight_female'),
    );
  }
}

