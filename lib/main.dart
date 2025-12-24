import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spy_a/view/player_entry_screen.dart';
import 'view_model/game_cubit.dart';

void main() {
  runApp(const UndercoverGameApp());
}

class UndercoverGameApp extends StatelessWidget {
  const UndercoverGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GameCubit()),
      ],
      child: MaterialApp(
        title: 'Undercover Game',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const PlayerEntryScreen(),
      ),
    );
  }
}