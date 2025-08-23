import 'dart:io';

import 'package:band_names/models/band.dart';
import 'package:band_names/services/socket_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Band> bands = [
    Band(id: '1', name: 'Metallica', votes: 50),
    Band(id: '2', name: 'Queen', votes: 85),
    Band(id: '3', name: 'Pink Floyd', votes: 100),
    Band(id: '4', name: 'Bon Jovi', votes: 40)
  ];

  @override
  Widget build(BuildContext context) {

    SocketService socketService = Provider.of<SocketService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Band Names', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        actions: [
          Container(
            margin: EdgeInsets.only( right: 10 ),
            child: socketService.serverStatus == ServerStatus.Offline ?
            Icon(Icons.offline_bolt, color: Colors.red) :
            Icon(Icons.check_circle, color: Colors.blue[300],)
          )
        ],
      ),
      body: ListView.builder(
        itemCount: bands.length,
        itemBuilder: (BuildContext context, int index) => _bandTile(bands[index])
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 1,
        onPressed: addNewBand,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _bandTile(Band band) {
    return Dismissible(
      key: Key(band.id!),
      direction: DismissDirection.startToEnd,
      onDismissed: (direction){
        print(direction);
      },
      background: Container(
        padding: EdgeInsets.only(left: 10),
        color: Colors.red,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('Delete band', style: TextStyle( color: Colors.white ))
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
          band.name!.substring(0, 2)
          )
        ),
        title: Text(band.name!),
        trailing: Text('${ band.votes }', style: TextStyle(fontSize: 20)),
        onTap: (){
          print(band.name);
        },
      ),
    );
  }

  addNewBand(){
    final textController = TextEditingController();

    if(Platform.isAndroid){
      return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('New band name:'),
            content: TextField(
              controller: textController,
            ),
            actions: [
              MaterialButton(
                  elevation: 5,
                  onPressed: ()=> addNameToList(textController.text ),
                  child: Text('Add')
              )
            ],
          );
        },
      );
    }
  }

  addNameToList(String name){
    print(name);
    if(name.isNotEmpty) {
      bands.add(Band(id: (bands.length + 1).toString(), name: name, votes: 0));
      setState(() {});
    }

    Navigator.pop(context);
  }
}
