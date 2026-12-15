import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Provider Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<CountProvider>(create: (_) => CountProvider()),
          FutureProvider<List<User>?>(
            create: (_) => UserProvider().loadUserData(),
            initialData: null,
          ),
          StreamProvider<int>(
            create: (_) => EventProvider().intStream(),
            initialData: 0,
          ),
        ],
        child: DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Provider Demo'),
              bottom: const TabBar(
                tabs: <Widget>[
                  Tab(icon: Icon(Icons.add)),
                  Tab(icon: Icon(Icons.person)),
                  Tab(icon: Icon(Icons.message)),
                ],
              ),
            ),
            body: const TabBarView(
              children: <Widget>[MyCountPage(), MyUserPage(), MyEventPage()],
            ),
          ),
        ),
      ),
    );
  }
}

// Страница счётчика (ChangeNotifierProvider)
class MyCountPage extends StatelessWidget {
  const MyCountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CountProvider state = Provider.of<CountProvider>(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Text(
            'ChangeNotifierProvider Example',
            style: TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 50),
          Text(
            '${state.counterValue}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          ButtonBar(
            alignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () => state.decrementCount(),
              ),
              Consumer<CountProvider>(
                builder: (context, value, child) {
                  return IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => value.incrementCount(),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Страница пользователей (FutureProvider)
class MyUserPage extends StatelessWidget {
  const MyUserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.all(10.0),
          child: Text(
            'FutureProvider Example, users loaded from a File',
            style: TextStyle(fontSize: 17),
          ),
        ),
        Expanded(
          child: Consumer<List<User>?>(
            builder: (context, users, _) {
              if (users == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  return Container(
                    height: 50,
                    color: Colors.grey[(index * 200) % 400],
                    child: Center(
                      child: Text(
                        '${users[index].firstName} ${users[index].lastName}'
                        '\nWebsite: ${users[index].website}',
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// Страница событий (StreamProvider)
class MyEventPage extends StatelessWidget {
  const MyEventPage({super.key});

  @override
  Widget build(BuildContext context) {
    final int value = Provider.of<int>(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('StreamProvider Example', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 50),
          Text('$value', style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }
}

// CountProvider (ChangeNotifier)
class CountProvider extends ChangeNotifier {
  int _count = 0;
  int get counterValue => _count;

  void incrementCount() {
    _count++;
    notifyListeners();
  }

  void decrementCount() {
    _count--;
    notifyListeners();
  }
}

// UserProvider (Future)
class UserProvider {
  final String _dataPath = 'assets/users.json';
  List<User>? users;

  Future<String> loadAsset() async {
    return await Future.delayed(const Duration(seconds: 2), () async {
      return await rootBundle.loadString(_dataPath);
    });
  }

  Future<List<User>> loadUserData() async {
    final dataString = await loadAsset();
    final Map<String, dynamic> jsonUserData = jsonDecode(dataString);
    final loaded = UserList.fromJson(jsonUserData['users']).users;
    users = loaded;
    debugPrint('done loading user! ${jsonEncode(loaded)}');
    return loaded;
  }
}

// EventProvider (Stream)
class EventProvider {
  Stream<int> intStream() {
    const Duration interval = Duration(seconds: 2);
    return Stream<int>.periodic(interval, (int count) => count + 1);
  }
}

// User model
class User {
  final String firstName, lastName, website;

  const User(this.firstName, this.lastName, this.website);

  User.fromJson(Map<String, dynamic> json)
    : firstName = json['first_name'],
      lastName = json['last_name'],
      website = json['website'];

  Map<String, dynamic> toJson() => {
    'first_name': firstName,
    'last_name': lastName,
    'website': website,
  };
}

class UserList {
  final List<User> users;

  UserList(this.users);

  UserList.fromJson(List<dynamic> json)
    : users = json.map((i) => User.fromJson(i)).toList();
}
