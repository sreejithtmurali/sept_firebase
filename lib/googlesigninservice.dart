import 'package:google_sign_in/google_sign_in.dart';

class Googlesigninservice {
  GoogleSignIn _googleSignIn=GoogleSignIn();

  Future<GoogleSignInAccount?> signinwithgoogle() async {
    try{
      GoogleSignInAccount ?user=await _googleSignIn.signIn();
      return user;
    }catch(e){
      print(e.toString());
    }
  }

  Future<bool> issignedin() async {
    return await _googleSignIn.isSignedIn();
  }
  Future<void> logout() async {
    await _googleSignIn.signOut();
  }

  Future<GoogleSignInAccount?> getcurrentuser() async {
    return await _googleSignIn.currentUser;
  }
}