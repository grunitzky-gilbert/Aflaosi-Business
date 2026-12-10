import "package:flutter/material.dart";
class AdviceBox extends StatelessWidget {
  final String advice_message;
  AdviceBox({required this.advice_message});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange[200],
      child: ListTile(
        leading: Icon(Icons.info, color: Colors.deepPurple),
        title: Text("${advice_message}", style: TextStyle(color: Colors.deepPurple)),
        trailing: Icon(Icons.close, color: Colors.deepPurple),
      ),
    );
  }
}