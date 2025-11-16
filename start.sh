#!/bin/bash

# Script de inicialização do ESP32 Manager

echo "=========================================="
echo "   ESP32 Manager - Inicialização Docker"
echo "=========================================="
echo ""

# Verifica se o Docker está instalado
if ! command -v docker &> /dev/null; then
    echo "❌ Docker não está instalado!"
    echo "   Instale: https://docs.docker.com/get-docker/"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose não está instalado!"
    echo "   Instale: https://docs.docker.com/compose/install/"
    exit 1
fi

echo "✓ Docker encontrado"
echo "✓ Docker Compose encontrado"
echo ""

# Cria diretórios necessários
echo "Criando diretórios..."
mkdir -p mosquitto/config
mkdir -p mosquitto/data
mkdir -p mosquitto/log

# Configura permissões (Linux/Mac)
if [[ "$OSTYPE" != "msys" && "$OSTYPE" != "win32" ]]; then
    echo "Configurando permissões..."
    chmod -R 777 mosquitto/data
    chmod -R 777 mosquitto/log
fi

echo ""
echo "Iniciando containers..."
docker-compose up -d

echo ""
echo "Aguardando serviços iniciarem..."
sleep 5

echo ""
echo "=========================================="
echo "   ✓ ESP32 Manager iniciado com sucesso!"
echo "=========================================="
echo ""
echo "📊 Serviços disponíveis:"
echo ""
echo "   Backend API:    http://localhost:80"
echo "   InfluxDB UI:    http://localhost:8086"
echo "   MQTT Broker:    mqtt://localhost:1883"
echo ""
echo "🔐 Credenciais InfluxDB:"
echo "   Username: admin"
echo "   Password: adminpassword"
echo "   Token:    my-super-secret-auth-token"
echo ""
echo "📝 Comandos úteis:"
echo "   Ver logs:       docker-compose logs -f"
echo "   Parar:          docker-compose stop"
echo "   Reiniciar:      docker-compose restart"
echo "   Remover tudo:   docker-compose down -v"
echo ""
echo "=========================================="
echo ""
echo "Agora execute o frontend:"
echo "   cd frontend"
echo "   npm install"
echo "   npm run dev"
echo ""
