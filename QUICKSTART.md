# 🚀 Quick Start - Teste Rápido

## ✅ O que foi alterado agora:

### Backend:
- ✅ **IP do broker FORÇADO para `192.168.137.1`**
- ✅ Apenas a porta pode ser configurada
- ✅ Não importa o que o frontend enviar, o backend sempre usa `192.168.137.1`

### Frontend:
- ✅ Campo de IP do broker removido
- ✅ Mostra banner informativo: "Broker MQTT (Fixo): 192.168.137.1"
- ✅ Apenas a porta MQTT pode ser configurada

---

## 🎯 Teste Agora:

### 1. Recarregue o frontend
```
Pressione Ctrl+Shift+R no navegador (http://localhost:3000)
```

### 2. Configure as credenciais
1. Clique em **⚙️ Configurações**
2. Você verá:
   ```
   🖥️ Broker MQTT (Fixo): 192.168.137.1
   Este é o IP do hotspot da sua máquina. Não pode ser alterado.
   ```
3. Configure:
   - **SSID**: Nome do seu hotspot
   - **Senha WiFi**: Senha do hotspot
   - **Porta MQTT**: `1883`
4. **💾 Salvar**

### 3. Adicionar Dispositivo
1. **➕ Adicionar Dispositivo**
2. Verifique se mostra:
   ```
   🖥️ Broker: 192.168.137.1:1883
   ```
3. Digite o ID (ex: "1")
4. **Iniciar Pareamento**

### 4. Verificar nos logs do backend

Abra um terminal e execute:
```powershell
docker-compose logs -f backend
```

Quando você clicar em "Iniciar Pareamento", deve aparecer:
```
🔵 MODO PAREAMENTO ATIVADO
Config: { ssid: '...', password: '...', broker: '192.168.137.1', port: '1883', id: '1' }
⚠️  Broker FORÇADO para: 192.168.137.1:1883
```

### 5. Ligar o ESP32

O ESP32 vai:
1. Procurar o hotspot
2. Conectar
3. Fazer GET para `http://192.168.137.1/ping?mac=...`
4. Receber as configs com `broker: "192.168.137.1"`
5. Salvar e reiniciar
6. Conectar ao MQTT em `192.168.137.1:1883`
7. Enviar heartbeat a cada 30s

---

## 🔍 Verificar se funcionou:

### No backend:
```powershell
docker-compose logs -f backend
```

Deve mostrar:
```
[PING] MAC: XX:XX:XX:XX:XX:XX | IP: 192.168.137.X
  → Modo pareamento ATIVADO. Enviando configurações...
  → Resposta: {"mac":"...","ssid":"...","broker":"192.168.137.1","port":"1883","id":"1"}
⚠️  Broker FORÇADO para: 192.168.137.1:1883

[HEARTBEAT] 1 (XX:XX:XX:XX:XX:XX) - 192.168.137.X
```

### No Mosquitto:
```powershell
docker-compose logs -f mosquitto
```

Deve mostrar:
```
New connection from 192.168.137.X:XXXXX on port 1883.
New client connected from 192.168.137.X:XXXXX as 1 (p2, c1, k60).
```

### No frontend:
- O dispositivo deve aparecer na lista
- Status: 🟢 Online
- MAC, IP e último ping devem estar visíveis

---

## 🐛 Se não funcionar:

1. **Verifique o monitor serial do ESP32** (115200 baud):
   ```
   Configurações MQTT:
   Broker: 192.168.137.1
    - Porta: 1883
    - ID: 1
   * Tentando se conectar ao Broker MQTT: 192.168.137.1
   ```

2. **Teste conectividade do ESP32 ao broker**:
   - O ESP32 consegue pingar `192.168.137.1`?
   - A porta 1883 está aberta?

3. **Firewall do Windows**:
   ```powershell
   # Adicionar regra para porta 1883
   netsh advfirewall firewall add rule name="MQTT Mosquitto" dir=in action=allow protocol=TCP localport=1883
   ```

4. **Verifique se o hotspot está ativo**:
   ```powershell
   ipconfig | findstr "192.168.137"
   ```
   Deve mostrar: `Endereço IPv4. . . . . . . . : 192.168.137.1`

---

## ✅ Sucesso!

Quando tudo estiver funcionando, você verá:
- ✅ Frontend mostrando dispositivo online
- ✅ Backend recebendo heartbeats a cada 30s
- ✅ Mosquitto com cliente conectado
- ✅ InfluxDB gravando dados (sem erros 401)

**Agora o broker está SEMPRE `192.168.137.1`, não importa o que você configure!** 🎉
