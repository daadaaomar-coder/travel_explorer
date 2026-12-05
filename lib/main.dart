import 'services/countryserv.dart';

void main() async {
  final countries = await CountryService().fetchCountries();
  print(countries.length);
  print(countries[0].name);
}