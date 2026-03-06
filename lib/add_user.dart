import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class AddUser extends StatefulWidget {
  const AddUser({super.key});

  @override
  State<AddUser> createState() => _AddUserState();
}

class _AddUserState extends State<AddUser> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final DatabaseReference _databaseReference = FirebaseDatabase.instance.ref();


  late Future<Map<String, Map<String, dynamic>>?>userdata;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    userdata=fetch();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _placeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<bool?> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final newuserref = _databaseReference.child("user").push();
        await newuserref.set({
          "id": newuserref.key,
          "name": _nameController.text.trim(),
          "phone": _phoneController.text.trim(),
          "email": _emailController.text.trim(),
          "place": _placeController.text.trim(),
          "password": _passwordController.text.trim(),
        });

        _passwordController.clear();
        _placeController.clear();
        _emailController.clear();
        _phoneController.clear();
        _nameController.clear();
        
        // // Refresh the list after successful add
        setState(() {
          userdata = fetch();
        });
        
        return true;
      } catch (e) {
        debugPrint(e.toString());
        return false;
      }
    }
    return null;
  }

  Future<Map<String, Map<String, dynamic>>?> fetch() async {
    try {
      final snapshot = await _databaseReference.child("user").get();
      if (snapshot.exists) {
        final rawdata = snapshot.value as Map<Object?, Object?>;
        var data = rawdata.map((key, value) => MapEntry(key.toString(), Map<String, dynamic>.from(value as Map)));
        return data;
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add User & User List'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
              //  _userFuture = fetch();
              });
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                      validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter your email';
                        if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return 'Please enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
                      keyboardType: TextInputType.phone,
                      validator: (value) => value == null || value.isEmpty ? 'Please enter phone' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _placeController,
                      decoration: const InputDecoration(labelText: 'Place', border: OutlineInputBorder()),
                      validator: (value) => value == null || value.isEmpty ? 'Please enter place' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                      obscureText: true,
                      validator: (value) => value == null || value.length < 6 ? 'Min 6 characters' : null,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        bool? status = await _submitForm();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(status == true ? "User Added Successfully" : "User Adding failed"),
                          backgroundColor: status == true ? Colors.green : Colors.red,
                        ));
                      },
                      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      child: const Text('Add User'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Divider(thickness: 2),
              const Text('Registered Users', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
              const SizedBox(height: 16),
              FutureBuilder(
                  future: userdata,
                  builder: (BuildContext context, AsyncSnapshot<Map<String, Map<String, dynamic>>?> snapshot) { 
                    if(snapshot.connectionState==ConnectionState.waiting){
                      return Center(child: CircularProgressIndicator(),);
                    }
                    if(snapshot.hasError){
                      return Center(child: Text("${snapshot.error}"),);
                    }
                    if(snapshot.hasData && snapshot.data!=null){
                      final usermap= snapshot.data!;
                      final userlist= usermap.values.toList();
                      final keylist= usermap.keys.toList();
                      return ListView.builder(
                        itemCount: userlist.length,
                        shrinkWrap: true, 
                        itemBuilder: (BuildContext context, int index) { 
                          var user= userlist[index];
                          var key=keylist[index];
                          return ListTile(
                            title: Text("${user["name"]}"),
                            subtitle: Text("${user["phone"]}"),
                            trailing: IconButton(onPressed: (){
                              _databaseReference.child("user").child(key).remove();
                              setState(() {
                                userdata=fetch();
                              });
                            }, icon: Icon(Icons.delete)),
                          );
                        },
                        
                      );
                    }
                    else{
                      return Center(child: Text("No Data"),);
                    }
                  },
                  )

            ],
          ),
        ),
      ),
    );
  }
}
