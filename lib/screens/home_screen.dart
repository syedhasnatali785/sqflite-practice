import 'package:flutter/material.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:sqlite_practice/database/database_handler.dart';
import 'package:sqlite_practice/model/notes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DatabaseHandler? databaseHandler;
  late Future<List<NotesModel>> notesList;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    databaseHandler = DatabaseHandler();
    loadData();
  }

  loadData() {
    notesList = databaseHandler!.getNotesList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          databaseHandler!
              .insert(
                NotesModel(
                  title: 'HASNAT',
                  age: 20,
                  description: 'flutter dev',
                  email: 'sydh@f',
                ),
              )
              .then((e) {
                setState(() {
                  loadData();
                });
              });
        },
      ),
      body: FutureBuilder(
        future: notesList,
        builder: (context, AsyncSnapshot<List<NotesModel>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return CircularProgressIndicator();
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No Notes Available.'));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  databaseHandler!.updateNote(
                    NotesModel(
                      title: 'update',
                      age: 22,
                      description: 'adsa dsaferg hhrthrwh r',
                      email: 'sa@djsi',
                      id: snapshot.data![index].id,
                    ),
                  );
                  setState(() {
                    notesList = databaseHandler!.getNotesList();
                  });
                },
                child: Dismissible(
                  background: Container(color: Colors.red),
                  key: ValueKey<int>(snapshot.data![index].id!),
                  onDismissed: (direction) {
                    setState(() {
                      notesList = databaseHandler!.getNotesList();
                      databaseHandler!.deleteNote(snapshot.data![index].id!);
                      snapshot.data![index];
                    });
                  },

                  direction: DismissDirection.endToStart,
                  child: Card(
                    child: ListTile(
                      title: Text(snapshot.data![index].title.toString()),
                      subtitle: Text(snapshot.data![index].description),
                      trailing: Text(snapshot.data![index].age.toString()),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
