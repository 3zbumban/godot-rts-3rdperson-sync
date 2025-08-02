import net from 'net';
import http from 'http';
const state = {}

const server = net.createServer((socket) => {
  console.log('Client connected:', socket.remoteAddress + ':' + socket.remotePort);

  socket.on('data', (data) => {
    console.log('\rReceived:', data.toString());

    if (!state.pos) {
      state.pos = {};
    }
    const jsonData = JSON.parse(data.toString().trim());
    console.log('Parsed JSON:', jsonData);
    state.pos = {...jsonData}
    socket.write('Echo: ' + data); // echo back
  });

  socket.on('end', () => {
    console.log('Client disconnected');
  });

  socket.on('error', (err) => {
    console.error('Socket error:', err);
  });
});


const PORT = 1337;
server.listen(PORT, () => {
  console.log('Server listening on port', PORT);
});


// SSE server that sends state messages down
const sseServer = http.createServer((req, res) => {
  // Add CORS headers for all requests
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.url === '/events') {
    res.writeHead(200, {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache',
      'Connection': 'keep-alive'
    });

    const sendState = () => {
      res.write(`data: ${JSON.stringify(state)}\n\n`);
    };

    // Send initial state
    sendState();

    // Set interval to send state updates every second
    const intervalId = setInterval(sendState, 1000);

    req.on('close', () => {
      clearInterval(intervalId);
      res.end();
    });
  } else if (req.url === '/' || req.url === '/index.html') {
    // Serve the HTML file
    import('fs').then(fs => {
      fs.readFile('./index.html', 'utf8', (err, data) => {
        if (err) {
          res.writeHead(404);
          res.end('File not found');
          return;
        }
        res.writeHead(200, { 'Content-Type': 'text/html' });
        res.end(data);
      });
    });
  } else {
    res.writeHead(404);
    res.end();
  }
});

const SSE_PORT = 3000;
sseServer.listen(SSE_PORT, () => {
  console.log('SSE server listening on port', SSE_PORT);
});