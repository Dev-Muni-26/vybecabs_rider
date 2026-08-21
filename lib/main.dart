import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'vybe_cabs_app.dart';
export 'core/core.dart';
export 'bloc/bloc.dart';
export 'repositories/repositories.dart';
export 'presentation/presentation.dart';

Future<void>  main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const VybeCabsApp());
}

