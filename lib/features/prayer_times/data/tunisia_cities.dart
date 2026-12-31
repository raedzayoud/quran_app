import '../domain/entities/prayer_settings.dart';
import '../domain/entities/prayer_time.dart';

const List<PrayerCity> tunisiaCities = [
  PrayerCity(id: 'tunis', name: 'تونس', latitude: 36.8065, longitude: 10.1815),
  PrayerCity(id: 'ariana', name: 'أريانة', latitude: 36.8663, longitude: 10.1646),
  PrayerCity(
    id: 'ben_arous',
    name: 'بن عروس',
    latitude: 36.7531,
    longitude: 10.2189,
  ),
  PrayerCity(id: 'manouba', name: 'منوبة', latitude: 36.8101, longitude: 10.0863),
  PrayerCity(id: 'nabeul', name: 'نابل', latitude: 36.4513, longitude: 10.7357),
  PrayerCity(
    id: 'zaghouan',
    name: 'زغوان',
    latitude: 36.4029,
    longitude: 10.1429,
  ),
  PrayerCity(
    id: 'bizerte',
    name: 'بنزرت',
    latitude: 37.2744,
    longitude: 9.8739,
  ),
  PrayerCity(id: 'beja', name: 'باجة', latitude: 36.7256, longitude: 9.1817),
  PrayerCity(
    id: 'jendouba',
    name: 'جندوبة',
    latitude: 36.5011,
    longitude: 8.7802,
  ),
  PrayerCity(id: 'le_kef', name: 'الكاف', latitude: 36.1742, longitude: 8.7049),
  PrayerCity(
    id: 'siliana',
    name: 'سليانة',
    latitude: 36.0849,
    longitude: 9.3708,
  ),
  PrayerCity(id: 'sousse', name: 'سوسة', latitude: 35.8256, longitude: 10.637),
  PrayerCity(
    id: 'monastir',
    name: 'المنستير',
    latitude: 35.777,
    longitude: 10.8262,
  ),
  PrayerCity(id: 'mahdia', name: 'المهدية', latitude: 35.5047, longitude: 11.0622),
  PrayerCity(id: 'sfax', name: 'صفاقس', latitude: 34.7406, longitude: 10.7603),
  PrayerCity(
    id: 'kairouan',
    name: 'القيروان',
    latitude: 35.6781,
    longitude: 10.0963,
  ),
  PrayerCity(
    id: 'kasserine',
    name: 'القصرين',
    latitude: 35.1676,
    longitude: 8.8365,
  ),
  PrayerCity(
    id: 'sidi_bouzid',
    name: 'سيدي بوزيد',
    latitude: 35.0382,
    longitude: 9.4849,
  ),
  PrayerCity(id: 'gabes', name: 'قابس', latitude: 33.8815, longitude: 10.0982),
  PrayerCity(
    id: 'medenine',
    name: 'مدنين',
    latitude: 33.3549,
    longitude: 10.5055,
  ),
  PrayerCity(
    id: 'tataouine',
    name: 'تطاوين',
    latitude: 32.9297,
    longitude: 10.4518,
  ),
  PrayerCity(id: 'gafsa', name: 'قفصة', latitude: 34.425, longitude: 8.7842),
  PrayerCity(id: 'tozeur', name: 'توزر', latitude: 33.9197, longitude: 8.1335),
  PrayerCity(id: 'kebili', name: 'قبلي', latitude: 33.7044, longitude: 8.969),
];

PrayerCity? findTunisiaCity(String id) {
  for (final city in tunisiaCities) {
    if (city.id == id) return city;
  }
  return null;
}

PrayerSettings settingsForCity(
  PrayerSettings current,
  PrayerCity city,
) {
  return current.copyWith(
    locationMode: PrayerLocationMode.manual,
    cityId: city.id,
    locationLabel: city.name,
    latitude: city.latitude,
    longitude: city.longitude,
  );
}
