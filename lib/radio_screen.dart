import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'radio_player_screen.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {

  List radios = [];
  List filteredRadios = [];

  bool loading = true;

  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchRadios();
  }

  Future fetchRadios() async {

    try {

      final response = await http.get(
        Uri.parse(
          "https://de1.api.radio-browser.info/json/stations/topvote/100"
        )
      );

      final data = json.decode(response.body);

      List valid = data.where((r){

        final url = r["url_resolved"];

        return url != null &&
               url.toString().isNotEmpty &&
               url.toString().startsWith("http");

      }).toList();

      setState(() {
        radios = valid;
        filteredRadios = radios;
        loading = false;
      });

    } catch(e) {
      print(e);
    }

  }

  void searchRadio(String value){

    setState(() {

      filteredRadios = radios.where((radio){

        return radio["name"]
            .toString()
            .toLowerCase()
            .contains(value.toLowerCase());

      }).toList();

    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFE4C3B3),

      appBar: AppBar(
        title: const Text("Radio App"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [

                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(

                    controller: searchController,

                    onChanged: searchRadio,

                    decoration: InputDecoration(
                      hintText: "Rechercher radio...",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: ListView.builder(

                    itemCount: filteredRadios.length,

                    itemBuilder: (context,index){

                      final radio = filteredRadios[index];

                      return ListTile(

                        leading: radio["favicon"] != null
                            ? Image.network(
                                radio["favicon"],
                                width: 40,
                                errorBuilder: (_,__,___)
                                => const Icon(Icons.radio),
                              )
                            : const Icon(Icons.radio),

                        title: Text(radio["name"]),

                        subtitle: Text(radio["country"] ?? ""),

                        trailing: const Icon(
                          Icons.play_circle_fill,
                          color: Colors.brown,
                        ),

                        onTap: (){

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RadioPlayerScreen(
                                radio: radio,
                              ),
                            ),
                          );

                        },

                      );

                    },
                  ),
                )

              ],
            ),
    );
  }
}