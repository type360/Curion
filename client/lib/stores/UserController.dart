import 'package:get/get.dart';

import '../api/user_api.dart';
import '../viewmodels/models.dart';

class UserController extends GetxController {
  final Rxn<UserProfile> user = Rxn<UserProfile>();
  final RxBool loading = false.obs;
  final RxString error = ''.obs;

  Future<void> load({bool force = false}) async {
    if (!force && user.value != null) return;
    loading.value = true;
    error.value = '';
    try {
      user.value = await userApi.getUserInfo();
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  void setUser(UserProfile profile) => user.value = profile;

  void clear() => user.value = null;
}
