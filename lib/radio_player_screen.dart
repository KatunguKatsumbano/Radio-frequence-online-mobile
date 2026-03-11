import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class RadioPlayerScreen extends StatefulWidget {

  final Map radio;

  const RadioPlayerScreen({super.key, required this.radio});

  @override
  State<RadioPlayerScreen> createState() => _RadioPlayerScreenState();
}

class _RadioPlayerScreenState extends State<RadioPlayerScreen> {

  final AudioPlayer player = AudioPlayer();

  bool playing = false;

  Future play() async {

    final url = widget.radio["url_resolved"];

    if(url == null) return;

    try{

      await player.stop();

      await player.setSource(UrlSource(url));

      await player.resume();

      setState(() {
        playing = true;
      });

    }catch(e){

      print("Erreur radio : $e");

    }

  }

  Future stop() async {

    await player.stop();

    setState(() {
      playing = false;
    });

  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final radio = widget.radio;

    return Scaffold(

      backgroundColor: const Color(0xFFE4C3B3),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Radio App"),
        centerTitle: true,
      ),

      body: Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Image.network(
            radio["favicon"] ?? "",
            height: 120,
            errorBuilder: (_,__,___)
            => const Icon(Icons.radio,size:120),
          ),

          const SizedBox(height:20),

          Text(
            "Station: ${radio["name"]}",
            style: const TextStyle(fontSize:18),
          ),

          Text("Pays: ${radio["country"] ?? ""}"),

          Text("Genre: ${radio["tags"] ?? ""}"),

          const SizedBox(height:60),

          Row(

            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              IconButton(
                iconSize:40,
                icon: const Icon(Icons.skip_previous),
                onPressed: (){},
              ),

              const SizedBox(width:20),

              GestureDetector(

                onTap: (){
                  playing ? stop() : play();
                },

                child: Container(

                  height:80,
                  width:80,

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF6B3F2F),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10
                      )
                    ],
                  ),

                  child: Icon(
                    playing ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size:40,
                  ),

                ),
              ),

              const SizedBox(width:20),

              IconButton(
                iconSize:40,
                icon: const Icon(Icons.skip_next),
                onPressed: (){},
              ),

            ],
          )

        ],
      ),
    );
  }
}