import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/material.dart';

enum ServerStatus{
  Online,
  Offline,
  Connecting
}

class SocketService with ChangeNotifier{
  ServerStatus _serverStatus = ServerStatus.Connecting;
  late IO.Socket _socket;
  SocketService(){
    this._initConfig();
  }

  void _initConfig(){
    _socket = IO.io('http://172.16.1.40:3001/', {
      'transports': ['websocket'],
      'autoConnect': true
    });

    _socket.onConnect((_) {
      _serverStatus = ServerStatus.Online;
      notifyListeners();
    });

    _socket.onDisconnect((_){
      _serverStatus = ServerStatus.Offline;
      notifyListeners();
    });

    _socket.on('nuevo-mensaje', ( payload ){
      print('Nuevo mensaje: $payload');
    });


  }

  ServerStatus get serverStatus => _serverStatus;

  IO.Socket get socket => _socket;
}