import 'package:debateseason_frontend_v1/core/network/dio_client.dart';
import 'package:debateseason_frontend_v1/features/notification/data/data_sources/notification_settings_data_source.dart';
import 'package:debateseason_frontend_v1/features/notification/data/repository_impls/notification_settings_repository_impl.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/repositories/notification_settings_repository.dart';
import 'package:debateseason_frontend_v1/features/notification/presentation/view_models/notification_settings_view_model.dart';
import 'package:get/get.dart';

class NotificationSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationSettingsDataSource>(
      () => NotificationSettingsDataSource(DioClient().dio),
    );
    Get.lazyPut<NotificationSettingsRepository>(
      () => NotificationSettingsRepositoryImpl(
        Get.find<NotificationSettingsDataSource>(),
      ),
    );
    Get.lazyPut(() => NotificationSettingsViewModel());
  }
}
