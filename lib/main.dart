import 'package:flutter/material.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/data/app_dependencies.dart';

/// Sprint 01 runs in demo mode: in-memory fake data, no network, no real
/// accounts (see README).
void main() {
  runApp(AheadApp(dependencies: AppDependencies.demo()));
}
