# Usa PowerShell para obter o IP de forma mais confiável
# Exclui: loopback (127.x), link-local (169.x), Docker (172.17-32.x), e hotspot (192.168.137.x)
WINDOWS_IP=$(powershell.exe -Command "(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { \$_.IPAddress -notlike '127.*' -and \$_.IPAddress -notlike '169.*' -and \$_.IPAddress -notlike '172.1[7-9].*' -and \$_.IPAddress -notlike '172.2[0-9].*' -and \$_.IPAddress -notlike '172.3[0-2].*' -and \$_.IPAddress -notlike '192.168.137.*' -and \$_.PrefixOrigin -ne 'WellKnown' } | Select-Object -First 1).IPAddress" 2>/dev/null | tr -d '\r')

if [ -z "$WINDOWS_IP" ]; then
    echo "❌ Não foi possível detectar o IP da rede WiFi/Ethernet"
    echo ""
    echo "📋 Descubra manualmente no Windows (PowerShell):"
    echo "   ipconfig"
    echo ""
    echo "Procure pelo adaptador WiFi conectado à sua rede (não o hotspot)."
    exit 1
fi

# Remove espaços em branco
WINDOWS_IP=$(echo "$WINDOWS_IP" | xargs)

echo "✅ IP da rede detectado: $WINDOWS_IP"
echo
echo "📌 Use este IP no frontend como endereço do broker MQTT!"
echo "   (Este é o IP da sua máquina na rede WiFi local)"
echo
echo "=========================================="


# Exporta para o docker-compose (usa HOST_IP que o backend espera)
export HOST_IP="$WINDOWS_IP"

echo "Iniciando containers..."
sudo -E docker-compose up -d --build

echo
echo "=========================================="
echo "   ✓ Containers iniciados!"
echo "=========================================="
echo
echo "🌐 IP detectado: $HOST_IP"
echo "   Use este IP no frontend para configurar o broker"
echo
echo "📊 Serviços disponíveis:"
echo "   Backend API:    http://localhost:3001"
echo "   InfluxDB UI:    http://localhost:8086"
echo "   MQTT Broker:    mqtt://localhost:1883"
echo
