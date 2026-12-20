import 'package:hydrated_bloc/hydrated_bloc.dart';

class BalanceVisibilityCubit extends HydratedCubit<bool> {
  BalanceVisibilityCubit() : super(true);

  void toggle() => emit(!state);

  @override
  bool? fromJson(Map<String, dynamic> json) => json['visible'] as bool?;

  @override
  Map<String, dynamic> toJson(bool state) => {'visible': state};
}
