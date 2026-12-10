import 'package:business/Home%20Screens/subscription_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/authentication/login.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:business/Home%20Screens/landing_page.dart';

class ProfileSettingsScreen extends StatefulWidget {
  final merchant_model vender;
  const ProfileSettingsScreen({Key? key, required this.vender})
    : super(key: key);

  @override
  _ProfileSettingsScreenState createState() =>
      _ProfileSettingsScreenState(vender: this.vender);
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final merchant_model vender;
  _ProfileSettingsScreenState({required this.vender});

  Widget? screen;

  @override
  void initState() {
    super.initState();
    screen = personalDetails(vender: vender);
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text("SETTINGS", style: TextStyle(color: Colors.black)),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 30),
              _drawerItem(
                icon: Icons.home,
                label: "Home",
                onTap: () {
                  Get.back();
                  ;
                },
              ),
              _drawerItem(
                icon: Icons.person,
                label: "Personal details",
                onTap: () {
                  setState(() {
                    screen = personalDetails(vender: vender);
                  });
                  Navigator.pop(context);
                },
              ),
              _drawerItem(
                icon: Icons.business,
                label: "Business details",
                onTap: () {
                  setState(() {
                    screen = businessDetails(vender: vender);
                  });
                  Navigator.pop(context);
                },
              ),
              _drawerItem(
                icon: Icons.phone,
                label: "Change phone number",
                onTap: () {
                  setState(() {
                    screen = ChangeBusinessPhone(vender: vender);
                  });
                  Navigator.pop(context);
                },
              ),
              _drawerItem(
                icon: Icons.password,
                label: "Change Password",
                onTap: () {
                  setState(() {
                    screen = ChangePassword(vender: vender);
                  });
                  Navigator.pop(context);
                },
              ),
              /*_drawerItem(
                icon: Icons.offline_bolt,
                label: "Upgrade Account",
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  prefs.remove("user");
                  Get.to(() => SubscriptionScreen(vendor: vender));
                },
              ),*/
              _drawerItem(
                icon: Icons.delete,
                label: "Delete Account",
                onTap: () async {
                  call_api call_Center = call_api();
                  final prefs = await SharedPreferences.getInstance();
                  call_Center
                      .deleteBusiness(vender.merchant_uid, vender.authorization)
                      .then((value) {
                        prefs.remove("user");
                        customSnackBar(
                          "Business account",
                          "Deleted successfully",
                          Palette.success,
                        );
                        Get.offAll(() => LandingPage());
                      });
                },
              ),
              _drawerItem(
                icon: Icons.offline_bolt,
                label: "Sign Out",
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  prefs.remove("user");
                  Get.offAll(() => LoginScreen());
                },
              ),
              _drawerItem(
                icon: Icons.share,
                label: "Invite Friends",
                onTap: () {
                  setState(() {
                    screen = inviteFriends();
                  });
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? size.width * 0.2 : 16,
          vertical: 16,
        ),
        child: Container(
          width: size.width > 1200 ? size.width * 0.5 : size.width,
          child: screen,
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple, size: 32),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        tileColor: Colors.grey[100],
        hoverColor: Colors.deepPurple[50],
      ),
    );
  }
}

class businessDetails extends StatelessWidget {
  final merchant_model vender;
  //final TextEditingController controller;
  businessDetails({Key? key, required this.vender}) : super(key: key);
  call_api call_Center = new call_api();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          const Text(
            "Business Details",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // Profile Picture
          Center(
            child: Stack(
              children: [
                Material(
                  child: InkWell(
                    onTap: () {},
                    child: vender.business_photo.isNotEmpty
                        ? Image.memory(
                            call_Center.convertBufferToUint8List(
                              vender.business_photo,
                            ),
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          )
                        : Icon(
                            Icons.account_circle,
                            size: 40,
                            color: Color(0xffaeaeae),
                          ),
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(3)),
                  clipBehavior: Clip.hardEdge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Form Fields
          TextFormField(
            keyboardType: TextInputType.text,
            initialValue: vender.business_name,
            obscureText: false,
            cursorColor: Palette.cursor,
            decoration: const InputDecoration(
              labelText: "Store Name",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),
          TextFormField(
            keyboardType: TextInputType.phone,
            initialValue: vender.business_phone_number,
            obscureText: false,
            cursorColor: Palette.cursor,
            decoration: const InputDecoration(
              labelText: "Business Phone",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            keyboardType: TextInputType.text,
            initialValue: vender.business_country,
            obscureText: false,
            cursorColor: Palette.cursor,
            decoration: const InputDecoration(
              labelText: "Business Country",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),
          TextFormField(
            keyboardType: TextInputType.text,
            initialValue: vender.business_city,
            obscureText: false,
            cursorColor: Palette.cursor,
            decoration: const InputDecoration(
              labelText: "Business City",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),
          TextFormField(
            initialValue: vender.authorization,
            obscureText: false,
            cursorColor: Palette.cursor,
            decoration: const InputDecoration(
              labelText: "Business Authorization Code",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> handler() async {
  final playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.aflasosi.business';
  final result = await Share.share(
    "Check this new app ${playStoreUrl}",
    subject: "A friend invite you to business from google play!",
    //sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size
  );
  // print("${result.toString()}");
  // if(result.status==ShareResultStatus.success){}
}

class ChangeBusinessPhone extends StatelessWidget {
  final merchant_model vender;
  //final TextEditingController controller;
  ChangeBusinessPhone({Key? key, required this.vender}) : super(key: key);
  TextEditingController phone_controller = new TextEditingController();
  call_api call_Center = new call_api();

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              const Text(
                "Change Business Phone Number",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              ElevatedButton.icon(
                onPressed: () async {
                  if (phone_controller.text != null &&
                      phone_controller.text.isPhoneNumber &&
                      phone_controller.text.length > 7) {
                    call_api callCenter = new call_api();
                    callCenter.Update_Business_phone(
                      vender.merchant_uid,
                      phone_controller.text,
                      vender.authorization,
                    ).then((value) {
                      if (value['message'] ==
                          'Business  phone number updated.') {
                        customSnackBar(
                          "Update",
                          value['message'],
                          Palette.success,
                        );
                      } else {
                        customSnackBar(
                          "Entry Error",
                          value['message'],
                          Palette.error,
                        );
                      }
                    });
                  } else {
                    customSnackBar(
                      "Entry Error",
                      "Field must not be empty",
                      Palette.error,
                    );
                    customSnackBar(
                      "Entry Error",
                      "Field must not be empty",
                      Palette.error,
                    );
                  }
                },
                icon: const Icon(Icons.save, color: Colors.deepPurple),
                label: const Text("Save"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Stack(
                  children: [
                    Material(
                      child: InkWell(
                        onTap: () {},
                        child: vender.business_photo.isNotEmpty
                            ? Image.memory(
                                call_Center.convertBufferToUint8List(
                                  vender.business_photo,
                                ),
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                              )
                            : Icon(
                                Icons.account_circle,
                                size: 40,
                                color: Color(0xffaeaeae),
                              ),
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(3)),
                      clipBehavior: Clip.hardEdge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Profile Picture
              // Form Fields
              TextFormField(
                keyboardType: TextInputType.phone,
                initialValue: vender.business_phone_number,
                cursorColor: Palette.cursor,
                decoration: const InputDecoration(
                  labelText: "Business Phone",
                  border: OutlineInputBorder(),
                ),
                //controller: phone_controller,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChangePassword extends StatelessWidget {
  final merchant_model vender;
  ChangePassword({Key? key, required this.vender}) : super(key: key);
  final TextEditingController pcontroller = new TextEditingController();
  final TextEditingController oldPcontroller = new TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              const Text(
                "Change Password",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),
              TextFormField(
                keyboardType: TextInputType.text,
                obscureText: true,
                cursorColor: Palette.cursor,
                controller: oldPcontroller,
                decoration: const InputDecoration(
                  labelText: "Enter Old Password",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                keyboardType: TextInputType.text,
                obscureText: true,
                cursorColor: Palette.cursor,
                controller: pcontroller,
                decoration: const InputDecoration(
                  labelText: "Enter New Password",
                  border: OutlineInputBorder(),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  if (pcontroller.text != null &&
                      oldPcontroller.text != pcontroller.text &&
                      pcontroller.text.length > 7) {
                    call_api callCenter = new call_api();
                    callCenter.Update_Business_password(
                      vender.merchant_email,
                      vender.merchant_uid,
                      oldPcontroller.text,
                      pcontroller.text,
                      vender.authorization,
                    ).then((value) {
                      if (value['message'] == 'Business password changeed') {
                        customSnackBar(
                          "Update",
                          value['message'],
                          Palette.success,
                        );
                      } else {
                        customSnackBar(
                          "Error",
                          value['message'],
                          Palette.error,
                        );
                      }
                    });
                  } else {
                    customSnackBar(
                      "Entry Error",
                      "Field must not be empty",
                      Palette.error,
                    );
                  }
                },
                icon: const Icon(Icons.save, color: Colors.deepPurple),
                label: const Text("Save"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class inviteFriends extends StatelessWidget {
  inviteFriends({Key? key}) : super(key: key);
  final TextEditingController pcontroller = new TextEditingController();
  final TextEditingController oldPcontroller = new TextEditingController();
  @override
  Widget build(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    final playStoreUrl =
        'https://play.google.com/store/apps/details?id=com.aflaosi.business';

    return Container(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              const Text(
                "Invite friends and families to earn a reward",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),
              TextFormField(
                initialValue: playStoreUrl,
                keyboardType: TextInputType.text,
                obscureText: false,
                cursorColor: Palette.cursor,
                decoration: const InputDecoration(
                  labelText: "link",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: handler,
                icon: const Icon(Icons.save, color: Colors.deepPurple),
                label: const Text("Invite a Friend"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class personalDetails extends StatelessWidget {
  final merchant_model vender;
  personalDetails({required this.vender});
  final TextEditingController name_controlle2r = new TextEditingController();
  call_api call_Center = new call_api();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          const Text(
            "Personal details",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          // Profile Picture
          Stack(
            children: [
              Material(
                child: InkWell(
                  onTap: () {},
                  child: vender.business_owner_photo.isNotEmpty
                      ? Image.memory(
                          call_Center.convertBufferToUint8List(
                            vender.business_owner_photo,
                          ),
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        )
                      : Icon(
                          Icons.account_circle,
                          size: 100,
                          color: Color(0xffaeaeae),
                        ),
                ),
                borderRadius: BorderRadius.all(Radius.circular(3)),
                clipBehavior: Clip.hardEdge,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Form Fields
          TextFormField(
            initialValue: vender.business_owner_name,
            obscureText: false,
            cursorColor: Palette.cursor,
            decoration: const InputDecoration(
              labelText: "Business\'s Owner Name",
              border: OutlineInputBorder(),
            ),
            // controller: name_controlle2r,
          ),
          ElevatedButton.icon(
            onPressed: () async {
              if (name_controlle2r.text != null) {
                call_api callCenter = new call_api();
                callCenter.Update_Business_owner(
                  vender.merchant_uid,
                  name_controlle2r!.text,
                  vender.authorization,
                ).then((value) {
                  if (value['message'] == 'Business  owner\'s name upadated.') {
                    customSnackBar("Update", "success", Palette.success);
                  } else {
                    customSnackBar("Error", value['message'], Palette.error);
                  }
                });
              } else {
                customSnackBar(
                  "Error",
                  "Field must not be empty",
                  Palette.error,
                );
              }
            },
            icon: const Icon(Icons.save, color: Colors.deepPurple),
            label: const Text("Save"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
          ),
        ],
      ),
    );
  }
}
