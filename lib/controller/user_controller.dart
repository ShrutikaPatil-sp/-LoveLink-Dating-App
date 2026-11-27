import 'package:shared_preferences/shared_preferences.dart';

class UserController{

  String email ="";
  String userId ="";
  bool isUserLoggedIn = false;


  void setSharedPrefData(Map <String , dynamic > obj )async{

    SharedPreferences sharedPreferencesObj = 
              await SharedPreferences.getInstance();
              await sharedPreferencesObj.setString("email", obj['email']);
              await sharedPreferencesObj.setString("userId", obj['userId']);
              await sharedPreferencesObj.setBool("isUserLoggedIn", obj['loginFlag']);
  }

  Future<void> getSharedPrefData()async {
       SharedPreferences sharedPreferencesObj = 
               await SharedPreferences.getInstance();

        email = sharedPreferencesObj.getString("email")??"";
        userId = sharedPreferencesObj.getString("userId")??"";
        isUserLoggedIn = sharedPreferencesObj.getBool("isUserLoggedIn")??false;
        
  }

}