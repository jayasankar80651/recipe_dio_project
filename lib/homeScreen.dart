import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:recipe_dio_project/description.dart';
import 'package:recipe_dio_project/recipe_model.dart';
class RecipeHomeScreen extends StatefulWidget {
  const RecipeHomeScreen({super.key});

  @override
  State<RecipeHomeScreen> createState() => _RecipeHomeScreenState();
}

class _RecipeHomeScreenState extends State<RecipeHomeScreen> {
  late Future<RecipeModelApi?> futureData;
  @override
  void initState() {
    super.initState();
    futureData = getData();
  }

  Future<RecipeModelApi?> getData() async {
    var dio=Dio();
    try {
      String url = "https://dummyjson.com/recipes";
     Response res = await dio.get(url);
      if (res.statusCode == 200) {
        return RecipeModelApi.fromJson(jsonDecode(res.data));
      } else {
        debugPrint("Failed with status: ${res.statusCode}");
        return null;
      }
    } catch (e) {
     debugPrint("Error: $e");
     return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyanAccent,
      appBar: AppBar(
        title: Text(
          "Recipe App",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.cyan,
      ),
      body: FutureBuilder(
        future: futureData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error:${snapshot.error}"));
          } else if (snapshot.hasData && snapshot.data != null) {
            final newrecipes=snapshot.data!.recipes;
            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: newrecipes.length,
              itemBuilder: (context, index) {
                final Recipe = newrecipes[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DescriptionScreen(recipe: Recipe,),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: EdgeInsets.all(10),
                    margin: EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: NetworkImage(Recipe.image),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          Recipe.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          Recipe.cuisine,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return Center(child: Text("No data Available"));
          }
        },
      ),
    );
  }
}
