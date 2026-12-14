import 'package:flutter/material.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/data/app_dependencies.dart';

void main() {
  // Sprint 01 demo mode: in-memory fakes (fictional Noa scenario), no network.
  runApp(AheadApp(dependencies: AppDependencies.demo()));
}
