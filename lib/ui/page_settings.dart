import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_rent/utils/utils.dart';
import 'package:home_rent/widgets/widgets.dart';

class SettingPage extends StatefulWidget {
  @override
  _SettingPageState createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  bool isLocalNotification = false;
  bool isPushNotification = true;
  bool isPrivateAccount = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          "Settings",
          style: TextStyle(fontFamily: "Exo2", color: textSecondaryLightColor),
        ),
        backgroundColor: Colors.white,
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: backgroundColor,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarIconBrightness: Brightness.light,
          systemNavigationBarColor: backgroundColor,
        ),
        child: Container(
          color: backgroundColor,
          child: SingleChildScrollView(
            physics: const ScrollPhysics(),
            child: Column(
              children: <Widget>[
                accountSection(),
                pushNotificationSection(),
                getHelpSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  SettingSection getHelpSection() {
    return SettingSection(
      headerText: "GET HELP",
      headerFontSize: 15.0,
      headerTextColor: Colors.black87,
      backgroundColor: Colors.white,
      disableDivider: false,
      children: <Widget>[
        TileRow(label: "Contact Us", disableDivider: false, onTap: () {}),
        TileRow(label: "Terms and Condition", disableDivider: false, onTap: () {}),
        TileRow(label: "Feedback", disableDivider: false, onTap: () {}),
        TileRow(label: "Log out", disableDivider: false, onTap: () {}),
      ],
    );
  }

  SettingSection accountSection() {
    return SettingSection(
      headerText: "ACCOUNT",
      headerFontSize: 15.0,
      headerTextColor: Colors.black87,
      backgroundColor: Colors.white,
      disableDivider: false,
      children: <Widget>[
        TileRow(
          label: "User Name",
          disabled: true,
          rowValue: "John Doe",
          disableDivider: false,
          onTap: () {},
        ),
        SwitchRow(
          label: "Private Account",
          disableDivider: false,
          value: isPrivateAccount,
          onSwitchChange: (switchStatus) {
            setState(() => isPrivateAccount = switchStatus);
          },
          onTap: () {},
        ),
        TileRow(
          label: "Change Password",
          disableDivider: false,
          onTap: () {},
        ),
      ],
    );
  }

  SettingSection pushNotificationSection() {
    return SettingSection(
      headerText: "PUSH NOTIFICATIONS",
      headerFontSize: 15.0,
      headerTextColor: Colors.black87,
      backgroundColor: Colors.white,
      disableDivider: false,
      children: <Widget>[
        SwitchRow(
          label: "Push Notification",
          disableDivider: false,
          value: isPushNotification,
          onSwitchChange: (switchStatus) {
            setState(() => isPushNotification = switchStatus);
          },
          onTap: () {},
        ),
        SwitchRow(
          label: "Local Notification",
          disableDivider: false,
          value: isLocalNotification,
          onSwitchChange: (switchStatus) {
            setState(() => isLocalNotification = switchStatus);
          },
          onTap: () {},
        ),
      ],
    );
  }
}

// -------------------- SWITCH ROW WIDGET --------------------
class SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final bool disableDivider;
  final Function(bool) onSwitchChange;
  final VoidCallback onTap;

  const SwitchRow({
    Key? key,
    required this.label,
    required this.value,
    required this.onSwitchChange,
    required this.onTap,
    this.disableDivider = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: Text(label),
          trailing: Switch(
            value: value,
            onChanged: onSwitchChange,
          ),
          onTap: onTap,
        ),
        if (!disableDivider) const Divider(height: 1),
      ],
    );
  }
}
