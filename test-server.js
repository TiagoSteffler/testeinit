const http = require('http');
const os = require('os');

const PORT = 80;

// Função para obter o IP do hotspot/adaptador de rede
function getLocalIP() {
    const interfaces = os.networkInterfaces();
    for (const name of Object.keys(interfaces)) {
        for (const iface of interfaces[name]) {
            // Ignora endereços internos e IPv6
            if (iface.family === 'IPv4' && !iface.internal) {
                console.log(`Interface: ${name} - IP: ${iface.address}`);
            }
        }
    }
}

const server = http.createServer((req, res) => {
    const clientIP = req.socket.remoteAddress;
    const url = req.url;
    const method = req.method;
    
    console.log(`\n[${new Date().toLocaleTimeString()}] ${method} ${url}`);
    console.log(`Cliente: ${clientIP}`);
    
    // Responde OK para qualquer requisição
    res.writeHead(200, { 
        'Content-Type': 'text/plain',
        'Access-Control-Allow-Origin': '*'
    });
    res.end('OK');
    
    console.log('Resposta: OK');
});

server.listen(PORT, '0.0.0.0', () => {
    console.log('='.repeat(50));
    console.log('🚀 SERVIDOR DE TESTE INICIADO');
    console.log('='.repeat(50));
    console.log(`Porta: ${PORT}`);
    console.log('\nEndereços IP disponíveis:');
    getLocalIP();
    console.log('\n✓ Aguardando requisições do ESP32...\n');
    console.log('='.repeat(50));
});

server.on('error', (err) => {
    if (err.code === 'EADDRINUSE') {
        console.error(`❌ ERRO: Porta ${PORT} já está em uso!`);
        console.error('   Feche outros servidores ou mude a porta.');
    } else if (err.code === 'EACCES') {
        console.error(`❌ ERRO: Sem permissão para usar a porta ${PORT}`);
        console.error('   Execute como administrador no Windows:');
        console.error('   PowerShell (Admin): node test-server.js');
    } else {
        console.error('❌ ERRO:', err.message);
    }
    process.exit(1);
});
