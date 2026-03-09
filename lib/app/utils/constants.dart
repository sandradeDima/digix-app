import 'package:flutter/material.dart';



  const baseUrl = "https://digixpoker.dimadevelop.com/api/auth";
  const urlPath = "https://digixpoker.dimadevelop.com/api/auth";
  const uri = "https://digixpoker.dimadevelop.com";
  var debug =true;
  log(String message){
    if(debug){
      print(message);
    }
  }


  // // const baseUrl = "http://192.168.5.168:8000/api/auth";
  // // const urlPath = "http://192.168.5.168:8000/api/auth";
  // // const uri = "http://192.168.5.168:8000";

  
  // // const baseUrl = "http://10.0.2.2:8000/api/auth";
  // // const urlPath = "http://10.0.2.2:8000/api/auth";
  // // const uri = "http://10.0.2.2:8000";


// const String baseUrl =
//     String.fromEnvironment("BASE_URL",
//         defaultValue: "https://digixpoker.dimadevelop.com/api/auth");

// const String urlPath = baseUrl;
// final String uri = baseUrl.replaceAll("/api/auth", "");



const PUSHER_APP_ID = "1923970";
const PUSHER_APP_KEY = "1f2bdba5852366a98f93";
const PUSHER_APP_CLUSTER = "sa1";
final kboxShadow = [
  BoxShadow(
    color: Colors.black.withOpacity(0.2),
    spreadRadius: 3,
    blurRadius: 4,
    offset: const Offset(0, 3), // changes position of shadow
  ),
];
