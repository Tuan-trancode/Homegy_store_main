import 'package:dio/dio.dart';
import 'package:flutter_test_api/data/repositories/auth_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/catalog_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/dealer_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/geo_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/invitation_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/member_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/partner_application_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/role_repository_impl.dart';
import 'package:flutter_test_api/data/repositories/workspace_repository_impl.dart';
import 'package:flutter_test_api/data/services/api_client.dart';
import 'package:flutter_test_api/data/services/auth_interceptor.dart';
import 'package:flutter_test_api/data/services/session_manager.dart';
import 'package:flutter_test_api/data/services/session_storage.dart';
import 'package:flutter_test_api/domain/repositories/auth_repository.dart';
import 'package:flutter_test_api/domain/repositories/catalog_repository.dart';
import 'package:flutter_test_api/domain/repositories/dealer_repository.dart';
import 'package:flutter_test_api/domain/repositories/geo_repository.dart';
import 'package:flutter_test_api/domain/repositories/invitation_repository.dart';
import 'package:flutter_test_api/domain/repositories/member_repository.dart';
import 'package:flutter_test_api/domain/repositories/partner_application_repository.dart';
import 'package:flutter_test_api/domain/repositories/role_repository.dart';
import 'package:flutter_test_api/domain/repositories/settings_repository.dart';
import 'package:flutter_test_api/domain/repositories/workspace_repository.dart';
import 'package:flutter_test_api/domain/use_cases/accept_invitation.dart';
import 'package:flutter_test_api/ui/core/themes/theme_view_model.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

Dio createDio(String baseUrl) => Dio(
  BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
  ),
);

List<SingleChildWidget> createProviders({
  required Dio apiDio,
  required Dio sessionDio,
  required SessionStorage sessionStorage,
  required SettingsRepository settings,
}) {
  final session = SessionManager(sessionDio, sessionStorage);
  apiDio.interceptors.add(AuthInterceptor(apiDio, session));
  final api = ApiClient(apiDio);
  return [
    Provider<AuthRepository>(create: (_) => AuthRepositoryImpl(api, session)),
    Provider<WorkspaceRepository>(
      create: (_) => WorkspaceRepositoryImpl(api, session, settings),
    ),
    Provider<InvitationRepository>(
      create: (_) => InvitationRepositoryImpl(api),
    ),
    Provider<PartnerApplicationRepository>(
      create: (_) => PartnerApplicationRepositoryImpl(api),
    ),
    Provider<CatalogRepository>(create: (_) => CatalogRepositoryImpl(api)),
    Provider<MemberRepository>(create: (_) => MemberRepositoryImpl(api)),
    Provider<RoleRepository>(create: (_) => RoleRepositoryImpl(api)),
    Provider<DealerRepository>(create: (_) => DealerRepositoryImpl(api)),
    Provider<GeoRepository>(create: (_) => GeoRepositoryImpl(api)),
    Provider<AcceptInvitation>(
      create: (context) => AcceptInvitation(context.read(), context.read()),
    ),
    ChangeNotifierProvider(create: (_) => ThemeViewModel(settings)),
    ChangeNotifierProvider(
      create: (context) => SessionViewModel(context.read(), context.read()),
    ),
  ];
}
