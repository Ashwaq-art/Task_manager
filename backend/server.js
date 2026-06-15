const express = require('express'); 
const http = require('http');
const socketIo = require('socket.io'); 
const cors = require('cors');
const app = express();
const server = http.createServer(app); 
const io = socketIo(server, {
cors: {
origin: "*"
}
});
app.use(cors()); 
app.use(express.json()); 
let tasks = [];
// API to get tasks 
app.get('/tasks', (req, res) => {
res.json(tasks);
});
// API to add task 
app.post('/tasks', (req, res) => {
const task = req.body; 
tasks.push(task); 
io.emit('taskAdded', task);
res.send("Task Added");
});
// Socket connection 
io.on('connection', (socket) => {
console.log("User Connected"); 
socket.on('addTask', (task) => {
tasks.push(task); 
io.emit('taskAdded', task);
});
socket.on('disconnect', () => { 
console.log("User Disconnected");
});
});
// Start server 
server.listen(5000, () => {
console.log("Server running on port 5000");
});
