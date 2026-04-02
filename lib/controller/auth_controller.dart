import 'package:get/get.dart';
import '../service/auth_service.dart';
import 'dart:convert';

class AuthController extends GetxController {
  var isLoading = false.obs;
  var userName = "".obs;
  var userEmail = "".obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserFromStorage(); 
  }

  void _loadUserFromStorage() async {
    final userData = await AuthService.getUser();
    if (userData != null) {
      userName.value = userData['name'] ?? "";
      userEmail.value = userData['email'] ?? "";
    }
  }

  Future<bool> login(String email, String password) async {
    isLoading(true);
    try {
      final response = await AuthService.login(email, password);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await AuthService.saveToken(data['token']);
        
  
        userName.value = data['user']['name'] ?? "";
        userEmail.value = data['user']['email'] ?? "";
    
        await AuthService.saveUser(userName.value, userEmail.value);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<bool> register(String name, String email, String password) async {
    isLoading(true);
    try {
      final response = await AuthService.register(name, email, password);
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        await AuthService.saveToken(data['token']);
        
        userName.value = name;
        userEmail.value = email;
        
        await AuthService.saveUser(name, email);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<void> logout() async {
    await AuthService.logout();
    userName.value = "";
    userEmail.value = "";
    Get.offAllNamed('/login'); 
  }
}