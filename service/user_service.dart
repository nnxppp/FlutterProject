class UserService {
  static Future<Map<String,dynamic>> getUserData() async{
    await Future.delayed(const Duration(seconds: 1));

    return{
      "name" : "Thanyarat Reawan",
      "email" : "thanyarat.rae@ku.th",
    };
  }
}