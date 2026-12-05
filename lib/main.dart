import 'services/countryserv.dart';

void main() async {
  print('Longueur de la clé : ${CountryService.apiKey.length}');
  final countries = await CountryService().fetchCountries();
  print(countries.length);
  print(countries[0].name);
}