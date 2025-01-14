import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

const baseUrl = "http://192.168.5.95:8000/api/auth";
const urlPath = "http://192.168.5.95:8000/api/auth";
const uri = "http://192.168.5.95:8000";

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
