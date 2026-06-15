import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
void main() { 
runApp(MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
 
@override
Widget build(BuildContext context) { 
return MaterialApp( 
debugShowCheckedModeBanner: false, 
home: TaskPage(),
);
}
}
class TaskPage extends StatefulWidget {
  const TaskPage({super.key});
 
@override
_TaskPageState createState() => _TaskPageState();
}
class _TaskPageState extends State<TaskPage> { 
List<String> tasks = [];
TextEditingController controller = TextEditingController(); 
late IO.Socket socket;
@override
void initState() { 
super.initState();
socket = IO.io('http://localhost:5000',
IO.OptionBuilder().setTransports(['websocket']).build());
socket.onConnect((_) { 
print("Connected");
});
socket.on('taskAdded', (data) { 
setState(() { 
tasks.add(data.toString());
});
});
}
void addTask() {
String task = controller.text; 
if (task.isNotEmpty) { 
socket.emit('addTask', task); 
controller.clear();
}
}
@override
Widget build(BuildContext context) { 
return Scaffold(
backgroundColor: Colors.grey[100],
appBar: AppBar(
title: Text("Task Manager"), 
centerTitle: true,
backgroundColor: Colors.deepPurple,
),
body: Column(
children: [
/// Task List 
Expanded(
child: tasks.isEmpty
? Center( 
child: Text(
"No Tasks Yet! Add a task below.",
style: TextStyle(fontSize: 18),
),
)
: ListView.builder(
padding: EdgeInsets.all(10), 
itemCount: tasks.length, 
itemBuilder: (context, index) { 
return Card(
elevation: 3,
margin: EdgeInsets.symmetric(vertical: 6), 
shape: RoundedRectangleBorder( 
borderRadius: BorderRadius.circular(12),
),
child: ListTile(
leading: Icon(Icons.task, color: Colors.deepPurple), 
title: Text(
tasks[index],
style: TextStyle(fontSize: 16),
),
),
);
},
),
),
/// Input Area 
Container(
padding: EdgeInsets.all(10), 
decoration: BoxDecoration( 
color: Colors.white, 
boxShadow: [
BoxShadow(color: Colors.grey.shade300, blurRadius: 5)
],
),
child: Row( 
children: [ 
Expanded(
child: TextField( 
controller: controller,
decoration: InputDecoration( 
hintText: "Enter a task...", 
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(10),
),
),
),
),
SizedBox(width: 10),
/// Send Button 
CircleAvatar(
backgroundColor: Colors.deepPurple, 
child: IconButton(
icon: Icon(Icons.send, color: Colors.white), 
onPressed: addTask,
),
)
],
),
)
],
),
);
}
}
