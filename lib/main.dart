import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _songNameCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _songTypeCtrl = TextEditingController();

  void addSong() async{
    String _songName = _songNameCtrl.text;
    String _name = _nameCtrl.text;
    String _songType = _songTypeCtrl.text;

    print("ิค่าที่เก็บ $_songName | $_name | $_songType");

    try{
      await FirebaseFirestore.instance.collection("songs").add({
        "songName" :_songName,
        "artis" : _name,
        "songType": _songType
      });

      _songNameCtrl.clear();
      _nameCtrl.clear();
      _songTypeCtrl.clear();
    }catch(e){
      print("เกิดข้อผิดพลาด : $e");
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(child: Column(children: [
        TextField(
          decoration: InputDecoration(labelText: "ชื่อเพลง"),
          controller: _songNameCtrl,
        ),
        TextField(
          decoration: InputDecoration(labelText: "ชื่อศิลปิน"),
          controller: _nameCtrl,
        ),
        TextField(
          decoration: InputDecoration(labelText: "แนวเพลง"),
          controller: _songTypeCtrl,
        ),
        ElevatedButton(onPressed: addSong, child: Text("บันทึก")),

        Expanded(child:
        StreamBuilder(
          stream: FirebaseFirestore.instance.collection("songs").snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator(),);
            }

            if (snapshot.hasError) {
              return Center(child: Text(snapshot.error.toString()),);
            }

            final docs = snapshot.data!.docs;

            return GridView.builder(
              itemCount: docs.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10
              ),
              itemBuilder: (context, index) {
                final songs = docs[index];
                final s = songs.data();

                return InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                        builder: (_) => SongDetail(song: s)));
                  },
                  child: Card(child: Center(
                      child: Text(s["songName"]))),
                );
              },
            );
          },
        ),
        ),
      ],),),
    );
  }
}

class SongDetail extends StatelessWidget{

  final song;

  const SongDetail({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Song Detail"),),
      body: Column(children: [
        Text(song["songName"]),
        Text(song["artis"]),
        Text(song["songType"]),
      ],),
    );
  }
}