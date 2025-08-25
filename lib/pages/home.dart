import 'dart:io';

import 'package:band_names/models/band.dart';
import 'package:band_names/services/socket_service.dart';
import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Band> bands = [];

  @override
  void initState() {
    final socketService = Provider.of<SocketService>(context, listen: false);
    socketService.socket.on('active-bands', (bands){
      this.bands = (bands as List).map( (band) => Band.fromMap(band)).toList();
      setState(() { });
    });
    super.initState();
  }

  @override
  void dispose() {
    final socketService = Provider.of<SocketService>(context, listen: false);
    socketService.socket.off('active-bands');
    super.dispose();
  }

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
      body: Column(
        children: [
          _showGraph(),
          Expanded(
            child: ListView.builder(
                itemCount: bands.length,
                itemBuilder: (BuildContext context, int index) => _bandTile(bands[index])
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 1,
        onPressed: addNewBand,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _bandTile(Band band) {

    final socketService = Provider.of<SocketService>(context, listen: false);

    return Dismissible(
      key: Key(band.id!),
      direction: DismissDirection.startToEnd,
      onDismissed: (direction){
        socketService.socket.emit('delete-band', {'id': band.id});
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
          socketService.socket.emit('vote-band', { 'id': band.id });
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
    if(name.isNotEmpty) {
      final socketService = Provider.of<SocketService>(context, listen: false);
      socketService.socket.emit('create-band', {
        'name': name
      });
    }
    Navigator.pop(context);
  }

  Widget _showGraph(){
    Map<String, double> dataMap = new Map();
    bands.forEach((band){
      dataMap.putIfAbsent(band.name!, ()=> band.votes!.toDouble());
    });

    return Container(
      width: double.infinity,
      height: 200,
      child: PieChart(dataMap: dataMap)
    );
  }
}
