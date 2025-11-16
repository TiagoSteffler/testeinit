@echo off
REM Script de inicialização do ESP32 Manager (Windows)

echo ==========================================
echo    ESP32 Manager - Inicializacao Docker
echo ==========================================
echo.

REM Verifica se o Docker está instalado
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo X Docker nao esta instalado!
    echo    Instale: https://docs.docker.com/get-docker/
    pause
    exit /b 1
)

docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    echo X Docker Compose nao esta instalado!
    echo    Instale: https://docs.docker.com/compose/install/
    pause
    exit /b 1
)

echo OK Docker encontrado
echo OK Docker Compose encontrado
echo.

REM Cria diretórios necessários
echo Criando diretorios...
if not exist mosquitto\config mkdir mosquitto\config
if not exist mosquitto\data mkdir mosquitto\data
if not exist mosquitto\log mkdir mosquitto\log

echo.
echo Iniciando containers...
docker-compose up -d

echo.
echo Aguardando servicos iniciarem...
timeout /t 5 /nobreak >nul

echo.
echo ==========================================
echo    OK ESP32 Manager iniciado com sucesso!
echo ==========================================
echo.
echo Servicos disponiveis:
echo.
echo    Backend API:    http://localhost:80
echo    InfluxDB UI:    http://localhost:8086
echo    MQTT Broker:    mqtt://localhost:1883
echo.
echo Credenciais InfluxDB:
echo    Username: admin
echo    Password: adminpassword
echo    Token:    my-super-secret-auth-token
echo.
echo Comandos uteis:
echo    Ver logs:       docker-compose logs -f
echo    Parar:          docker-compose stop
echo    Reiniciar:      docker-compose restart
echo    Remover tudo:   docker-compose down -v
echo.
echo ==========================================
echo.
echo Agora execute o frontend:
echo    cd frontend
echo    npm install
echo    npm run dev
echo.
pause
