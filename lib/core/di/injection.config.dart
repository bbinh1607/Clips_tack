// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:clips_tack/app/cubit/app_settings_cubit.dart' as _i444;
import 'package:clips_tack/core/di/app_module.dart' as _i148;
import 'package:clips_tack/features/auth/data/datasources/auth_data_source.dart'
    as _i779;
import 'package:clips_tack/features/auth/data/datasources/user_data_source.dart'
    as _i424;
import 'package:clips_tack/features/auth/data/repositories/auth_repository_impl.dart'
    as _i429;
import 'package:clips_tack/features/auth/domain/repositories/auth_repository.dart'
    as _i791;
import 'package:clips_tack/features/auth/domain/usecases/auth_check_login_usecase.dart'
    as _i814;
import 'package:clips_tack/features/auth/domain/usecases/auth_google_login_usecase.dart'
    as _i985;
import 'package:clips_tack/features/auth/domain/usecases/auth_login_usecase.dart'
    as _i122;
import 'package:clips_tack/features/auth/domain/usecases/auth_logout_usecase.dart'
    as _i803;
import 'package:clips_tack/features/auth/domain/usecases/auth_register_usecase.dart'
    as _i425;
import 'package:clips_tack/features/clipboard/data/datasources/clipboard_local_data_source.dart'
    as _i688;
import 'package:clips_tack/features/clipboard/data/datasources/clipboard_system_data_source.dart'
    as _i58;
import 'package:clips_tack/features/clipboard/data/repositories/clipboard_repository_impl.dart'
    as _i228;
import 'package:clips_tack/features/clipboard/domain/repositories/clipboard_repository.dart'
    as _i144;
import 'package:clips_tack/features/clipboard/domain/usecases/add_clipboard_item.dart'
    as _i556;
import 'package:clips_tack/features/clipboard/domain/usecases/clipboard_usecases.dart'
    as _i904;
import 'package:clips_tack/features/clipboard/domain/usecases/delete_clipboard_item.dart'
    as _i560;
import 'package:clips_tack/features/clipboard/domain/usecases/load_clipboard_items.dart'
    as _i303;
import 'package:clips_tack/features/clipboard/domain/usecases/read_clipboard_text.dart'
    as _i184;
import 'package:clips_tack/features/clipboard/domain/usecases/save_clipboard_items.dart'
    as _i23;
import 'package:clips_tack/features/clipboard/domain/usecases/sort_clipboard_items.dart'
    as _i616;
import 'package:clips_tack/features/clipboard/domain/usecases/toggle_clipboard_lock.dart'
    as _i441;
import 'package:clips_tack/features/clipboard/domain/usecases/toggle_clipboard_pin.dart'
    as _i362;
import 'package:clips_tack/features/clipboard/domain/usecases/update_clipboard_item.dart'
    as _i540;
import 'package:clips_tack/features/clipboard/domain/usecases/write_clipboard_text.dart'
    as _i756;
import 'package:clips_tack/features/clipboard/presentation/bloc/clipboard_bloc.dart'
    as _i934;
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:go_router/go_router.dart' as _i583;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    gh.factory<_i444.AppSettingsCubit>(() => _i444.AppSettingsCubit());
    gh.lazySingleton<_i583.GoRouter>(() => appModule.router);
    gh.lazySingleton<_i560.DeleteClipboardItem>(
      () => const _i560.DeleteClipboardItem(),
    );
    gh.lazySingleton<_i616.SortClipboardItems>(
      () => _i616.SortClipboardItems(),
    );
    gh.lazySingleton<_i688.ClipboardLocalDataSource>(
      () => _i688.ClipboardLocalDataSourceImpl(),
    );
    gh.lazySingleton<_i58.ClipboardSystemDataSource>(
      () => _i58.ClipboardSystemDataSourceImpl(),
    );
    gh.lazySingleton<_i424.UserDataSource>(
      () => _i424.UserDataSourceImpl(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i144.ClipboardRepository>(
      () => _i228.ClipboardRepositoryImpl(
        gh<_i688.ClipboardLocalDataSource>(),
        gh<_i58.ClipboardSystemDataSource>(),
      ),
    );
    gh.lazySingleton<_i779.AuthDataSource>(
      () => _i779.AuthDataSourceImpl(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i303.LoadClipboardItems>(
      () => _i303.LoadClipboardItems(
        gh<_i144.ClipboardRepository>(),
        gh<_i616.SortClipboardItems>(),
      ),
    );
    gh.lazySingleton<_i184.ReadClipboardText>(
      () => _i184.ReadClipboardText(gh<_i144.ClipboardRepository>()),
    );
    gh.lazySingleton<_i23.SaveClipboardItems>(
      () => _i23.SaveClipboardItems(gh<_i144.ClipboardRepository>()),
    );
    gh.lazySingleton<_i756.WriteClipboardText>(
      () => _i756.WriteClipboardText(gh<_i144.ClipboardRepository>()),
    );
    gh.lazySingleton<_i556.AddClipboardItem>(
      () => _i556.AddClipboardItem(gh<_i616.SortClipboardItems>()),
    );
    gh.lazySingleton<_i441.ToggleClipboardLock>(
      () => _i441.ToggleClipboardLock(gh<_i616.SortClipboardItems>()),
    );
    gh.lazySingleton<_i362.ToggleClipboardPin>(
      () => _i362.ToggleClipboardPin(gh<_i616.SortClipboardItems>()),
    );
    gh.lazySingleton<_i540.UpdateClipboardItem>(
      () => _i540.UpdateClipboardItem(gh<_i616.SortClipboardItems>()),
    );
    gh.lazySingleton<_i791.AuthRepository>(
      () => _i429.AuthRepositoryImpl(
        gh<_i779.AuthDataSource>(),
        gh<_i424.UserDataSource>(),
      ),
    );
    gh.factory<_i122.AuthLoginUseCase>(
      () => _i122.AuthLoginUseCase(repository: gh<_i791.AuthRepository>()),
    );
    gh.factory<_i814.AuthCheckLoginUseCase>(
      () => _i814.AuthCheckLoginUseCase(gh<_i791.AuthRepository>()),
    );
    gh.factory<_i985.AuthGoogleLoginUseCase>(
      () => _i985.AuthGoogleLoginUseCase(gh<_i791.AuthRepository>()),
    );
    gh.factory<_i803.AuthLogoutUseCase>(
      () => _i803.AuthLogoutUseCase(gh<_i791.AuthRepository>()),
    );
    gh.factory<_i425.AuthRegisterUseCase>(
      () => _i425.AuthRegisterUseCase(gh<_i791.AuthRepository>()),
    );
    gh.lazySingleton<_i904.ClipboardUseCases>(
      () => _i904.ClipboardUseCases(
        gh<_i303.LoadClipboardItems>(),
        gh<_i23.SaveClipboardItems>(),
        gh<_i184.ReadClipboardText>(),
        gh<_i756.WriteClipboardText>(),
        gh<_i556.AddClipboardItem>(),
        gh<_i540.UpdateClipboardItem>(),
        gh<_i362.ToggleClipboardPin>(),
        gh<_i441.ToggleClipboardLock>(),
        gh<_i560.DeleteClipboardItem>(),
      ),
    );
    gh.factory<_i934.ClipboardBloc>(
      () => _i934.ClipboardBloc.create(gh<_i904.ClipboardUseCases>()),
    );
    return this;
  }
}

class _$AppModule extends _i148.AppModule {}
