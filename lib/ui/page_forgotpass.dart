import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:home_rent/ui/page_login.dart';
import 'package:home_rent/widgets/widgets.dart';
import 'package:home_rent/utils/utils.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _email;

  late Screen size;

  bool validateAndSave() {
    final form = _formKey.currentState;
    if (form != null && form.validate()) {
      form.save();
      return true;
    }
    return false;
  }

  /// LOCAL-ONLY password reset simulation
  void validateAndSubmit() {
    if (validateAndSave()) {
      Fluttertoast.showToast(
        msg: "If this email exists, reset instructions were sent",
        toastLength: Toast.LENGTH_LONG,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    size = Screen(MediaQuery.of(context).size);

    return Container(
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        top: true,
        child: Scaffold(
          appBar: AppBar(
            elevation: 0.0,
            backgroundColor: Colors.transparent,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: colorCurve),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          backgroundColor: backgroundColor,
          resizeToAvoidBottomInset: false,
          body: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    _forgotGradientText(),
                    SizedBox(height: size.getWidthPx(24)),
                    _header(),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.getWidthPx(16),
                      ),
                      child: _emailField(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Column _header() => Column(
        children: <Widget>[
          _passwordIconWidget(),
          SizedBox(height: size.getWidthPx(24)),
          Text(
            "Please fill your details below",
            style: TextStyle(fontSize: size.hp(2)),
          ),
        ],
      );

  GradientText _forgotGradientText() {
    return GradientText(
      'Forgot password',
      gradient: LinearGradient(
        colors: [Colors.blue[700]!, Colors.blue[700]!],
      ),
      style: TextStyle(
        fontFamily: 'Exo2',
        fontSize: size.wp(10),
        fontWeight: FontWeight.bold,
      ),
    );
  }

  CircleAvatar _passwordIconWidget() {
    return CircleAvatar(
      maxRadius: size.getWidthPx(82),
      backgroundColor: colorCurve,
      child: Image.asset("assets/icons/imgforgot.png"),
    );
  }

  BoxField _emailWidget() {
    return BoxField(
      hintText: "Enter email",
      lableText: "Email",
      obscureText: false,
      onSaved: (value) => _email = value,
      validator: validateEmail,
      icon: Icons.email,
      iconColor: colorCurve,
    );
  }

  Column _emailField() => Column(
        children: <Widget>[
          _emailWidget(),
          SizedBox(height: size.getWidthPx(20)),
          _submitButtonWidget(),
        ],
      );

  Container _submitButtonWidget() {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: size.getWidthPx(20),
        horizontal: size.getWidthPx(16),
      ),
      width: size.getWidthPx(200),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorCurve,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30.0),
          ),
        ),
        onPressed: validateAndSubmit,
        child: const Text(
          "Submit",
          style: TextStyle(
            fontFamily: 'Exo2',
            color: Colors.white,
            fontSize: 20.0,
          ),
        ),
      ),
    );
  }

  String? validateEmail(String? value) {
    RegExp regExp = RegExp(Constants.PATTERN_EMAIL, caseSensitive: false);
    if (value == null || value.isEmpty) {
      return "Email is required";
    } else if (!regExp.hasMatch(value)) {
      return "Enter a valid email address";
    }
    return null;
  }
}
