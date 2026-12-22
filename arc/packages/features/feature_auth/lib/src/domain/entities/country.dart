import 'package:equatable/equatable.dart';

final class Country extends Equatable {
  const Country(this.name, this.dialCode, this.flag);

  final String name;
  final String dialCode;
  final String flag;

  static const nigeria = Country('Nigeria', '234', '🇳🇬');

  static const List<Country> all = [
    nigeria,
    Country('United States', '1', '🇺🇸'),
    Country('United Kingdom', '44', '🇬🇧'),
    Country('Brazil', '55', '🇧🇷'),
    Country('Mexico', '52', '🇲🇽'),
    Country('Argentina', '54', '🇦🇷'),
    Country('United Arab Emirates', '971', '🇦🇪'),
    Country('Singapore', '65', '🇸🇬'),
    Country('India', '91', '🇮🇳'),
  ];

  String e164(String national) => '+$dialCode${national.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^0+'), '')}';

  @override
  List<Object?> get props => [dialCode, name];
}
