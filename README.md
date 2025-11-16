# ESP32 Manager

Sistema minimalista para gerenciamento de dispositivos ESP32 via MQTT.

## 📋 Pré-requisitos

- **WSL2** (Windows Subsystem for Linux)
- **Docker Desktop** com integração WSL2
- Node.js (v16+) no WSL
- Hotspot móvel configurado com senha "12345678"

---

## ⚠️ IMPORTANTE: Configuração WSL + Hotspot

Para que o ESP32 consiga se conectar ao backend rodando no WSL através do hotspot do Windows, é necessário configurar **port forwarding**.

### 1. Execute o script de configuração (Como Administrador no PowerShell):

```powershell
.\setup-wsl-port-forward.ps1
```

Este script irá:
- ✅ Detectar o IP do WSL automaticamente
- ✅ Configurar redirecionamento de portas (3001, 1883, 8086)
- ✅ Adicionar regras no firewall do Windows

### 2. Verificar se funcionou:

```powershell
netsh interface portproxy show all
```

**Você deve ver algo como:**
```
Listen on 0.0.0.0:3001    Connect to 172.x.x.x:3001
Listen on 0.0.0.0:1883    Connect to 172.x.x.x:1883
Listen on 0.0.0.0:8086    Connect to 172.x.x.x:8086
```

### 3. Para remover as regras (se necessário):

```powershell
netsh interface portproxy reset
```

---

## 🚀 Instalação no WSL

### 1. Iniciar os containers Docker

Use o script que detecta o IP automaticamente:

```bash
bash detect-ip.sh
```

Ou manualmente:

```bash
# Detecta o IP do WSL
export HOST_IP=$(ip -4 addr show | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | grep -v '127.0.0.1' | grep -v '^172\.(1[7-9]|2[0-9]|3[0-2])\.' | head -1)

# Inicia os containers
sudo -E docker-compose up -d
```

### 2. Configurar Port Forwarding (Windows)

**Execute no PowerShell como Administrador:**

```powershell
.\setup-wsl-port-forward.ps1
```

### 3. Iniciar o Frontend

```bash
cd frontend
npm install
npm run dev
```

Acesse: http://localhost:3000

---

## 📱 Como usar

1. **Configurar port forwarding** (PowerShell como Admin):
   ```powershell
   .\setup-wsl-port-forward.ps1
   ```

2. **Iniciar containers no WSL**:
   ```bash
   bash detect-ip.sh
   ```

3. **Iniciar frontend**:
   ```bash
   cd frontend && npm run dev
   ```

4. **Configurar hotspot móvel** no Windows com senha "12345678"

5. **Abrir frontend** (http://localhost:3000)

6. **Clicar em "⚙️ Configurações"**

7. **Detectar IP automaticamente** ou inserir manualmente

8. **Configurar WiFi e MQTT**, depois salvar

9. **Clicar em "Adicionar Dispositivo"** → **"Iniciar Pareamento"**

10. **Ligar o ESP32** - ele vai:
    - Buscar redes abertas ou com senha "12345678"
    - Conectar ao hotspot (192.168.137.1)
    - Fazer requisição GET /ping?mac=... na porta **3001**
    - Receber configurações em JSON
    - Reiniciar e conectar à rede WiFi configurada
    - Enviar heartbeats MQTT a cada 30s

## 🔧 Funcionamento

- **Pareamento**: ESP32 conecta ao hotspot → GET /ping?mac=... → recebe JSON com configs
- **Heartbeat**: ESP32 publica em `device/{id}/heartbeat` a cada 30s
- **Status**: Dispositivo fica offline após 90s sem heartbeat
- **InfluxDB**: Salva histórico de heartbeats e pareamentos

## 📡 Endpoints da API

### GET /ping?mac={MAC}
Endpoint de pareamento. Retorna "OK" quando modo pareamento está desativado, ou JSON com configurações quando ativado.

### GET /api/devices
Lista todos os dispositivos conectados.

### GET /api/devices/history
Histórico de heartbeats do InfluxDB (últimas 24h).

### POST /api/pairing/start
Inicia modo de pareamento.
Body: `{ ssid, password, broker, port, id }`

### POST /api/pairing/stop
Para modo de pareamento.

### GET /api/pairing/status
Retorna status do pareamento.

## 📂 Estrutura

```
backend/
  server.js          # Backend Express + MQTT + InfluxDB
  package.json
  .env.example
  
frontend/
  src/
    App.vue          # Interface Vue minimalista
    main.js
  package.json
  vite.config.js
  index.html
  
src/
  main.cpp           # Firmware ESP32
```

## 🔐 Fluxo de Pareamento

```
1. Usuário ativa modo pareamento no frontend
2. ESP32 sem configuração busca redes WiFi
3. ESP32 tenta conectar em redes abertas OU com senha "12345678"
4. ESP32 conecta ao hotspot móvel
5. ESP32 faz GET para gateway:80/ping?mac={MAC}
6. Backend responde com JSON:
   {
     "mac": "AA:BB:CC:DD:EE:FF",
     "ssid": "RedeWiFi",
     "password": "senha",
     "broker": "192.168.1.100",
     "port": "1883",
     "id": "esp32_sala"
   }
7. ESP32 salva configs no SPIFFS
8. ESP32 reinicia
9. ESP32 conecta à rede WiFi configurada
10. ESP32 conecta ao broker MQTT
11. ESP32 envia heartbeat a cada 30s
```

## � Comandos Docker Úteis

```bash
# Ver logs de todos os containers
docker-compose logs -f

# Ver logs de um container específico
docker-compose logs -f backend
docker-compose logs -f mosquitto
docker-compose logs -f influxdb

# Parar todos os containers
docker-compose stop

# Reiniciar containers
docker-compose restart

# Remover tudo (containers + volumes)
docker-compose down -v

# Reconstruir imagens
docker-compose build --no-cache
docker-compose up -d
```

## 🔗 URLs dos Serviços

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:3001
- **InfluxDB UI**: http://localhost:8086
- **MQTT Broker**: mqtt://localhost:1883

**Credenciais InfluxDB:**
- Username: `admin`
- Password: `adminpassword`
- Token: `my-super-secret-auth-token`

## 🐛 Troubleshooting

### ESP32 não conecta ao servidor (Falha ao conectar)

**Problema**: ESP32 conecta ao hotspot mas não consegue fazer requisição ao backend.

**Causa**: Backend está no WSL, mas o hotspot do Windows tem IP diferente.

**Solução**:

1. **Configure port forwarding** (PowerShell como Admin):
   ```powershell
   .\setup-wsl-port-forward.ps1
   ```

2. **Verifique se as regras foram criadas**:
   ```powershell
   netsh interface portproxy show all
   ```

3. **Teste do WSL se o servidor responde**:
   ```bash
   curl http://localhost:3001/
   ```

4. **Teste do Windows se o forwarding funciona**:
   ```powershell
   curl http://192.168.137.1:3001/
   ```

5. **Se não funcionar, verifique o firewall** do Windows - pode estar bloqueando as conexões.

---

### Detecção de IP não funciona no frontend

**Solução**: Use o script `detect-ip.sh` para iniciar os containers:

```bash
bash detect-ip.sh
```

Isso detecta o IP do WSL e passa para o backend automaticamente.

---

**Erro "port is already allocated":**
- Algum serviço está usando a porta
- Pare outros serviços ou mude a porta no `docker-compose.yml`

**Erro "permission denied" no Linux:**
```bash
sudo usermod -aG docker $USER
# Faça logout e login novamente
```

### Backend não inicia na porta 80

- **Docker**: Porta já está mapeada corretamente
- **Manual**: Execute como Administrador ou mude para porta 8080 no `.env`

### ESP32 não conecta ao hotspot

- Verifique se a senha é "12345678"
- Verifique se o hotspot está ativo
- O IP do hotspot deve estar acessível (geralmente 192.168.137.1)

### InfluxDB não conecta

**Docker:**
- Os containers devem estar na mesma rede
- Use `http://influxdb:8086` (não localhost) no backend

**Manual:**
- Verifique se o InfluxDB está rodando
- Verifique URL e token no `.env`
- Crie o bucket: `influx bucket create --name esp32-devices --org esp32-org`

### MQTT não funciona

**Docker:**
- Use `mqtt://mosquitto:1883` (não localhost) no backend
- Verifique logs: `docker-compose logs mosquitto`

**Manual:**
- Verifique se o Mosquitto está rodando: `mosquitto -v`
- Porta padrão: 1883
