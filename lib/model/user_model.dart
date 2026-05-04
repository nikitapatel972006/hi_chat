
class UserModel{
final String uid;
final String name;
final String email;
final String photo;

UserModel ({required this.uid,
required this.name,
  required this.email,
  required this.photo
});
factory UserModel.fromMap(Map<String,dynamic> data){
  return UserModel(
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photo: data['photo'] ?? ''
  );

}
Map<String,dynamic> toMap() {
  return {
'uid':uid,
'name':name,
'email':email,
'photo':photo
};
}

}











