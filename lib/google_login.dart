import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sept_firebase/googlesigninservice.dart';

class GoogleLogin extends StatefulWidget {
  const GoogleLogin({super.key});

  @override
  State<GoogleLogin> createState() => _GoogleLoginState();
}

class _GoogleLoginState extends State<GoogleLogin> {
  GoogleSignInAccount? user;

  Googlesigninservice _googlesigninservice=Googlesigninservice();

  Future<void> signInwithGoogle() async {
    try {
     var data = await _googlesigninservice.signinwithgoogle();
     if(data!=null){
      setState(() {
        user=data;
      });
     }
    } catch (e) {
      print(e.toString());
    }
  }
  Future<void> islogin() async {
    var s=await _googlesigninservice.issignedin();
    print("status::::::$s");
    if(s){
      var data=await _googlesigninservice.getcurrentuser();
      print(data!.displayName);
      if(data!=null){
        setState(() {
          user=data;
        });
      }
    }
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    islogin();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _body());
  }

  Widget? _body() {
    if (user != null) {
      return Column(
        mainAxisAlignment: .center,
        children: [
          CircleAvatar(
            backgroundImage: NetworkImage(user!.photoUrl!),
            radius: 100,
          ),
          Text("${user!.displayName}"),
          Text("${user!.email}"),
          Text("${user!.id}"),
          ElevatedButton(onPressed: () async {
            await _googlesigninservice.logout();
            setState(() {
              user=null;
            });
          }, child: Text("Logout"))
        ],
      );
    } else {
      return Center(
        child: ElevatedButton(
          onPressed: () async {
            await signInwithGoogle();
          },
          child: Text("SignInWithGoogle"),
        ),
      );
    }
  }
}
