import '../models/feature_spec.dart';

abstract class FeatureRepository {
  List<FeatureSpec> getFeatures();

  FeatureSpec? findById(String id) {
    for (final feature in getFeatures()) {
      if (feature.id == id) {
        return feature;
      }
    }
    return null;
  }
}
