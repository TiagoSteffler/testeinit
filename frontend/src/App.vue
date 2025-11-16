<template>
  <div class="container">
    <header>
      <h1>ESP32 Manager</h1>
      <div class="header-buttons">
        <button @click="showSettings = true" class="btn-secondary">⚙️ Configurações</button>
        <button @click="showAddDevice = true" class="btn-primary">+ Adicionar Dispositivo</button>
      </div>
    </header>

    <!-- Modal de Configurações -->
    <div v-if="showSettings" class="modal" @click.self="showSettings = false">
      <div class="modal-content">
        <h2>Configurações Padrão</h2>
        <p style="color: #666; margin-bottom: 20px;">
          Configure os valores padrão para pareamento de novos dispositivos.
        </p>
        
        <div class="form">
          <div class="form-group">
            <label>SSID da rede WiFi:</label>
            <input v-model="settings.ssid" placeholder="Ex: MinhaRede" />
          </div>
          
          <div class="form-group">
            <label>Senha WiFi:</label>
            <input v-model="settings.password" type="password" placeholder="********" />
          </div>
          
          <div class="form-group">
            <label>IP do Broker MQTT:</label>
            
            <!-- Seletor de modo -->
            <div class="ip-mode-selector">
              <button 
                @click="selectIPMode('auto')" 
                :class="['mode-btn', { active: ipDetectionMode === 'auto' }]"
                type="button"
              >
                🤖 Detectar Automaticamente
              </button>
              <button 
                @click="selectIPMode('manual')" 
                :class="['mode-btn', { active: ipDetectionMode === 'manual' }]"
                type="button"
              >
                ✏️ Inserir Manualmente
              </button>
            </div>
            
            <!-- Modo Automático -->
            <div v-if="ipDetectionMode === 'auto'">
              <button 
                @click="detectIPs" 
                class="btn-detect-full" 
                type="button"
                :disabled="detectingIP"
              >
                {{ detectingIP ? '🔍 Detectando...' : '🔍 Detectar IPs Disponíveis' }}
              </button>
              
              <!-- Lista de IPs detectados -->
              <div v-if="detectedIPs.length > 0" class="ip-selector">
                <div 
                  v-for="(ip, index) in detectedIPs" 
                  :key="index"
                  @click="selectDetectedIP(ip.address)"
                  :class="['ip-option', { 
                    selected: settings.brokerIP === ip.address,
                    recommended: ip.recommended 
                  }]"
                >
                  <div class="ip-info">
                    <strong>{{ ip.address }}</strong>
                    <span class="ip-interface">{{ ip.name }}</span>
                    <span v-if="ip.recommended" class="badge-recommended">✓ Recomendado</span>
                  </div>
                </div>
              </div>
              
              <div v-if="detectedIPs.length === 0 && !detectingIP" class="alert-info">
                ℹ️ Clique em "Detectar IPs" para encontrar automaticamente o IP da sua máquina
              </div>
            </div>
            
            <!-- Modo Manual -->
            <div v-if="ipDetectionMode === 'manual'">
              <input 
                v-model="settings.brokerIP" 
                placeholder="Ex: 192.168.0.238"
                class="ip-input-manual"
              />
              <small class="hint-text">
                ℹ️ Digite o IP da sua máquina na rede WiFi
              </small>
              
              <!-- Helper de ajuda -->
              <div style="margin-top: 10px;">
                <button @click="showIPHelper = !showIPHelper" class="btn-help" type="button">
                  {{ showIPHelper ? '❌ Fechar ajuda' : '❓ Como descobrir meu IP?' }}
                </button>
              </div>
              
              <div v-if="showIPHelper" class="ip-helper">
                <h4>📋 Como descobrir o IP da sua máquina:</h4>
                <div class="helper-step">
                  <strong>1. Abra o Terminal (Linux/WSL) ou CMD/PowerShell (Windows)</strong>
                </div>
                <div class="helper-step">
                  <strong>2. Execute:</strong>
                  <div style="margin: 5px 0;">
                    <strong>Linux/WSL:</strong> <code class="command-box">ip addr show | grep inet</code>
                  </div>
                  <div style="margin: 5px 0;">
                    <strong>Windows:</strong> <code class="command-box">ipconfig | findstr /i "IPv4"</code>
                  </div>
                </div>
                <div class="helper-step">
                  <strong>3. Procure pela interface WiFi ou Ethernet</strong>
                  <p style="margin: 5px 0; color: #666; font-size: 13px;">
                    Use o IP que começa com <code>192.168.</code> ou <code>10.</code>
                  </p>
                </div>
              </div>
            </div>
          </div>
          
          <div class="form-group">
            <label>Porta MQTT:</label>
            <input v-model="settings.port" placeholder="1883" type="number" />
            <small class="hint-text">Porta padrão: 1883</small>
          </div>
        </div>

        <div style="margin-top: 20px; display: flex; gap: 10px; flex-wrap: wrap;">
          <button @click="saveSettings" class="btn-success">💾 Salvar</button>
          <button @click="clearCache" class="btn-warning">🗑️ Limpar Cache</button>
          <button @click="showSettings = false" class="btn-secondary">Cancelar</button>
        </div>
      </div>
    </div>

    <!-- Modal de Adicionar Dispositivo -->
    <div v-if="showAddDevice" class="modal" @click.self="showAddDevice = false">
      <div class="modal-content">
        <h2>Adicionar Dispositivo</h2>
        <p style="color: #666; margin-bottom: 20px;">
          Ligue o ESP32 próximo ao hotspot móvel para pareamento.
        </p>
        
        <div class="form">
          <div class="info-box">
            <p><strong>📡 SSID:</strong> {{ pairingForm.ssid || 'Não configurado' }}</p>
            <p><strong>🔐 Senha:</strong> {{ pairingForm.password ? '••••••••' : 'Não configurado' }}</p>
            <p><strong>🖥️ Broker:</strong> 
              <code class="broker-code">{{ pairingForm.brokerIP || 'Não configurado' }}:{{ pairingForm.port || '1883' }}</code>
            </p>
          </div>
          
          <div class="alert-warning" v-if="!canStartPairing">
            ⚠️ Configure as credenciais em <strong>Configurações</strong> antes de parear
          </div>
          
          <div class="form-group">
            <label>ID do dispositivo (opcional):</label>
            <input v-model="pairingForm.id" placeholder="Ex: esp32_sala" />
            <small style="color: #666;">Se vazio, será gerado automaticamente baseado no MAC.</small>
          </div>
        </div>

        <div style="margin-top: 20px; display: flex; gap: 10px;">
          <button 
            v-if="!pairingActive" 
            @click="startPairing" 
            class="btn-success"
            :disabled="!canStartPairing"
          >
            Iniciar Pareamento
          </button>
          <button 
            v-else 
            @click="stopPairing" 
            class="btn-danger"
          >
            Parar Pareamento
          </button>
          <button @click="showAddDevice = false" class="btn-secondary">Cancelar</button>
        </div>

        <div v-if="pairingActive" class="pairing-status">
          <div class="pulse"></div>
          <p>Aguardando ESP32 conectar...</p>
        </div>
      </div>
    </div>

    <!-- Lista de Dispositivos -->
    <div class="devices-section">
      <div class="section-header">
        <h2>Dispositivos ({{ devices.length }})</h2>
        <button @click="fetchDevices" class="btn-refresh">🔄 Atualizar</button>
      </div>

      <div v-if="loading" class="loading">Carregando...</div>

      <div v-else-if="devices.length === 0" class="empty-state">
        <p>Nenhum dispositivo cadastrado</p>
        <button @click="showAddDevice = true" class="btn-primary">Adicionar primeiro dispositivo</button>
      </div>

      <div v-else class="devices-grid">
        <div 
          v-for="device in devices" 
          :key="device.mac" 
          class="device-card"
          :class="{ offline: device.status === 'offline' }"
        >
          <div class="device-header">
            <h3>{{ device.id }}</h3>
            <span class="status-badge" :class="device.status">
              {{ device.status === 'online' ? '🟢 Online' : '🔴 Offline' }}
            </span>
          </div>
          <div class="device-info">
            <p><strong>MAC:</strong> {{ device.mac }}</p>
            <p><strong>IP:</strong> {{ device.ip || 'N/A' }}</p>
            <p><strong>Último ping:</strong> {{ formatTime(device.lastSeen) }}</p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import axios from 'axios';

export default {
  name: 'App',
  data() {
    return {
      devices: [],
      loading: false,
      showAddDevice: false,
      showSettings: false,
      pairingActive: false,
      showIPHelper: false,
      detectingIP: false,
      detectedIPs: [],
      ipDetectionMode: 'auto', // 'auto' ou 'manual'
      settings: {
        ssid: '',
        password: '',
        port: '1883',
        brokerIP: ''
      },
      pairingForm: {
        ssid: '',
        password: '',
        port: '1883',
        id: '',
        brokerIP: ''
      }
    };
  },
  computed: {
    canStartPairing() {
      return this.pairingForm.ssid && 
             this.pairingForm.password && 
             this.pairingForm.port &&
             this.pairingForm.brokerIP;
    }
  },
  mounted() {
    this.loadSettings();
    this.fetchDevices();
    this.checkPairingStatus();
    
    // Atualiza lista a cada 5s
    setInterval(() => {
      this.fetchDevices();
    }, 5000);
  },
  methods: {
    selectIPMode(mode) {
      this.ipDetectionMode = mode;
      if (mode === 'auto' && this.detectedIPs.length === 0) {
        // Detecta automaticamente ao mudar para modo auto
        this.detectIPs();
      }
    },
    
    async detectIPs() {
      this.detectingIP = true;
      try {
        const response = await axios.get('/api/network/interfaces');
        this.detectedIPs = response.data.interfaces || [];
        
        if (this.detectedIPs.length === 0) {
          alert('⚠️ Nenhum IP detectado. Use o modo manual.');
          this.ipDetectionMode = 'manual';
        } else if (this.detectedIPs.length === 1) {
          // Auto-seleciona se houver apenas um IP
          this.settings.brokerIP = this.detectedIPs[0].address;
        } else {
          // Auto-seleciona o recomendado se houver
          const recommended = this.detectedIPs.find(ip => ip.recommended);
          if (recommended) {
            this.settings.brokerIP = recommended.address;
          }
        }
      } catch (err) {
        console.error('Erro ao detectar IPs:', err);
        alert('❌ Erro ao detectar IPs. Use o modo manual.');
        this.ipDetectionMode = 'manual';
      } finally {
        this.detectingIP = false;
      }
    },
    
    selectDetectedIP(address) {
      this.settings.brokerIP = address;
    },
    
    loadSettings() {
      const saved = localStorage.getItem('esp32_settings');
      if (saved) {
        this.settings = JSON.parse(saved);
        // Copia para o form de pareamento
        this.pairingForm.ssid = this.settings.ssid;
        this.pairingForm.password = this.settings.password;
        this.pairingForm.port = this.settings.port;
        this.pairingForm.brokerIP = this.settings.brokerIP || '';
      }
    },
    
    saveSettings() {
      if (!this.settings.brokerIP) {
        alert('⚠️ Por favor, configure o IP do broker MQTT');
        return;
      }
      
      // Validação simples de IP
      const ipRegex = /^(\d{1,3}\.){3}\d{1,3}$/;
      if (!ipRegex.test(this.settings.brokerIP)) {
        alert('⚠️ IP inválido. Use o formato: 192.168.0.238');
        return;
      }
      
      localStorage.setItem('esp32_settings', JSON.stringify(this.settings));
      
      // Atualiza o form de pareamento
      this.pairingForm.ssid = this.settings.ssid;
      this.pairingForm.password = this.settings.password;
      this.pairingForm.port = this.settings.port;
      this.pairingForm.brokerIP = this.settings.brokerIP;
      
      this.showSettings = false;
      
      // Mostra o IP completo com porta
      const brokerAddress = `${this.settings.brokerIP}:${this.settings.port}`;
      alert(`✅ Configurações salvas com sucesso!\n\n📡 Broker MQTT:\n${brokerAddress}\n\nOs ESP32 se conectarão a este endereço.`);
    },
    
    clearCache() {
      if (confirm('⚠️ Isso vai apagar TODAS as configurações salvas. Deseja continuar?')) {
        localStorage.removeItem('esp32_settings');
        
        // Reseta para valores padrão
        this.settings = {
          ssid: '',
          password: '',
          port: '1883',
          brokerIP: ''
        };
        this.pairingForm = {
          ssid: '',
          password: '',
          port: '1883',
          id: '',
          brokerIP: ''
        };
        this.detectedIPs = [];
        this.ipDetectionMode = 'auto';
        
        alert('🗑️ Cache limpo! Configure novamente.');
      }
    },
    
    async fetchDevices() {
      try {
        const response = await axios.get('/api/devices');
        this.devices = response.data;
      } catch (err) {
        console.error('Erro ao buscar dispositivos:', err);
      }
    },
    
    async checkPairingStatus() {
      try {
        const response = await axios.get('/api/pairing/status');
        this.pairingActive = response.data.active;
      } catch (err) {
        console.error('Erro ao verificar status de pareamento:', err);
      }
    },
    
    async startPairing() {
      try {
        await axios.post('/api/pairing/start', this.pairingForm);
        this.pairingActive = true;
        alert('Modo pareamento ativado! Ligue o ESP32 próximo ao hotspot.');
      } catch (err) {
        console.error('Erro ao iniciar pareamento:', err);
        alert('Erro ao iniciar pareamento');
      }
    },
    
    async stopPairing() {
      try {
        await axios.post('/api/pairing/stop');
        this.pairingActive = false;
        this.showAddDevice = false;
        this.fetchDevices();
      } catch (err) {
        console.error('Erro ao parar pareamento:', err);
      }
    },
    
    formatTime(timestamp) {
      if (!timestamp) return 'N/A';
      const diff = Date.now() - timestamp;
      const seconds = Math.floor(diff / 1000);
      
      if (seconds < 60) return `${seconds}s atrás`;
      const minutes = Math.floor(seconds / 60);
      if (minutes < 60) return `${minutes}min atrás`;
      const hours = Math.floor(minutes / 60);
      return `${hours}h atrás`;
    }
  }
};
</script>

<style scoped>
.container {
  max-width: 1200px;
  margin: 0 auto;
}

header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: white;
  padding: 20px;
  border-radius: 8px;
  box-shadow: 0 2px 4px rgba(0,0,0,0.1);
  margin-bottom: 20px;
}

.header-buttons {
  display: flex;
  gap: 10px;
}

h1 {
  font-size: 24px;
  color: #333;
}

.btn-primary, .btn-secondary, .btn-success, .btn-danger, .btn-refresh, .btn-warning {
  padding: 10px 20px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 14px;
  transition: all 0.2s;
}

.btn-primary {
  background: #007bff;
  color: white;
}

.btn-primary:hover { background: #0056b3; }
.btn-primary:disabled { background: #ccc; cursor: not-allowed; }

.btn-secondary {
  background: #6c757d;
  color: white;
}

.btn-success {
  background: #28a745;
  color: white;
}

.btn-danger {
  background: #dc3545;
  color: white;
}

.btn-warning {
  background: #ffc107;
  color: #333;
}

.btn-refresh {
  background: transparent;
  border: 1px solid #ddd;
  color: #666;
}

.modal {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0,0,0,0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
}

.modal-content {
  background: white;
  padding: 30px;
  border-radius: 8px;
  max-width: 500px;
  width: 90%;
  box-shadow: 0 4px 20px rgba(0,0,0,0.2);
}

.modal-content h2 {
  margin-bottom: 10px;
  color: #333;
}

.form-group {
  margin-bottom: 15px;
}

.form-group label {
  display: block;
  margin-bottom: 5px;
  color: #555;
  font-size: 14px;
}

.form-group input {
  width: 100%;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-size: 14px;
}

.pairing-status {
  margin-top: 20px;
  padding: 15px;
  background: #e7f3ff;
  border-radius: 6px;
  text-align: center;
  color: #0066cc;
}

.pulse {
  width: 12px;
  height: 12px;
  background: #0066cc;
  border-radius: 50%;
  margin: 0 auto 10px;
  animation: pulse 1.5s infinite;
}

@keyframes pulse {
  0%, 100% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.5; transform: scale(1.2); }
}

.devices-section {
  background: white;
  padding: 20px;
  border-radius: 8px;
  box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.section-header h2 {
  font-size: 20px;
  color: #333;
}

.loading {
  text-align: center;
  padding: 40px;
  color: #666;
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: #999;
}

.empty-state p {
  margin-bottom: 20px;
  font-size: 16px;
}

.devices-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
}

.device-card {
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  padding: 20px;
  transition: all 0.2s;
}

.device-card:hover {
  border-color: #007bff;
  box-shadow: 0 4px 12px rgba(0,123,255,0.1);
}

.device-card.offline {
  opacity: 0.6;
  border-color: #dc3545;
}

.device-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15px;
}

.device-header h3 {
  font-size: 18px;
  color: #333;
}

.status-badge {
  padding: 4px 12px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 500;
}

.status-badge.online {
  background: #d4edda;
  color: #155724;
}

.status-badge.offline {
  background: #f8d7da;
  color: #721c24;
}

.device-info p {
  margin: 8px 0;
  font-size: 14px;
  color: #666;
}

.device-info strong {
  color: #333;
}

.info-box {
  background: #f8f9fa;
  padding: 15px;
  border-radius: 6px;
  margin-bottom: 20px;
  border-left: 4px solid #007bff;
}

.info-box p {
  margin: 8px 0;
  font-size: 14px;
  color: #333;
}

.form-group small {
  display: block;
  margin-top: 5px;
  font-size: 12px;
}

.form-group .hint-text {
  color: #666;
}

.form-group .error-text {
  color: #dc3545;
  font-weight: 500;
}

.form-group .input-error {
  border-color: #dc3545 !important;
  background-color: #fff5f5;
}

.broker-code {
  background: #e9ecef;
  padding: 2px 8px;
  border-radius: 4px;
  font-family: monospace;
  font-size: 13px;
  color: #007bff;
}

.alert-warning {
  background: #fff3cd;
  border: 1px solid #ffc107;
  border-radius: 6px;
  padding: 12px;
  margin-bottom: 15px;
  color: #856404;
  font-size: 14px;
}

.info-banner {
  background: #e7f3ff;
  border-left: 4px solid #007bff;
  border-radius: 6px;
  padding: 15px;
  margin-bottom: 20px;
}

.info-banner code {
  background: #fff;
  padding: 4px 8px;
  border-radius: 4px;
  font-family: monospace;
  font-size: 14px;
  color: #007bff;
  font-weight: bold;
}

/* Seletor de IPs */
.ip-mode-selector {
  display: flex;
  gap: 10px;
  margin-bottom: 15px;
}

.mode-btn {
  flex: 1;
  padding: 10px;
  border: 2px solid #dee2e6;
  background: white;
  border-radius: 6px;
  cursor: pointer;
  font-size: 14px;
  transition: all 0.2s;
  font-weight: 500;
}

.mode-btn:hover {
  border-color: #007bff;
  background: #f8f9fa;
}

.mode-btn.active {
  border-color: #007bff;
  background: #007bff;
  color: white;
}

.btn-detect-full {
  width: 100%;
  background: #17a2b8;
  color: white;
  border: none;
  padding: 12px;
  border-radius: 6px;
  cursor: pointer;
  font-size: 14px;
  font-weight: 500;
  margin-bottom: 15px;
  transition: all 0.2s;
}

.btn-detect-full:hover:not(:disabled) {
  background: #138496;
}

.btn-detect-full:disabled {
  background: #6c757d;
  cursor: not-allowed;
  opacity: 0.6;
}

.btn-help {
  background: #6c757d;
  color: white;
  border: none;
  padding: 8px 16px;
  border-radius: 4px;
  cursor: pointer;
  font-size: 13px;
}

.btn-help:hover {
  background: #5a6268;
}

.ip-input-manual {
  width: 100%;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-size: 14px;
  margin-top: 10px;
}

.btn-detect {
  background: #17a2b8;
  color: white;
  border: none;
  padding: 8px 16px;
  border-radius: 4px;
  cursor: pointer;
  font-size: 14px;
  flex: 1;
}

.btn-detect:hover {
  background: #138496;
}

.ip-helper {
  background: #f8f9fa;
  border: 2px solid #007bff;
  border-radius: 8px;
  padding: 16px;
  margin: 10px 0;
}

.ip-helper h4 {
  margin: 0 0 12px 0;
  color: #007bff;
  font-size: 16px;
}

.helper-step {
  margin: 10px 0;
  padding: 10px;
  background: white;
  border-radius: 4px;
  border-left: 3px solid #007bff;
}

.helper-step strong {
  display: block;
  margin-bottom: 5px;
  color: #333;
}

.command-box {
  display: inline-block;
  background: #2d2d2d;
  color: #fff;
  padding: 8px 12px;
  border-radius: 4px;
  font-family: 'Courier New', monospace;
  font-size: 13px;
  margin: 5px 0;
}

.btn-copy {
  margin-left: 8px;
  padding: 4px 10px;
  font-size: 12px;
  background: #28a745;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
}

.btn-copy:hover {
  background: #218838;
}

.helper-example {
  margin-top: 12px;
  padding: 12px;
  background: #d4edda;
  border: 1px solid #c3e6cb;
  border-radius: 4px;
}

.helper-example strong {
  color: #155724;
}

.helper-example code {
  display: block;
  margin: 5px 0;
  font-family: 'Courier New', monospace;
  font-size: 13px;
  color: #333;
}

.ip-selector {
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin-top: 10px;
}

.ip-option {
  background: #f8f9fa;
  border: 2px solid #dee2e6;
  border-radius: 6px;
  padding: 12px;
  cursor: pointer;
  transition: all 0.2s;
}

.ip-option:hover {
  border-color: #007bff;
  background: #e7f3ff;
}

.ip-option.selected {
  border-color: #007bff;
  background: #e7f3ff;
}

.ip-option.recommended {
  border-color: #28a745;
}

.ip-option.selected.recommended {
  border-color: #28a745;
  background: #d4edda;
}

.ip-info {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.ip-info strong {
  font-family: monospace;
  font-size: 16px;
  color: #007bff;
}

.ip-interface {
  font-size: 12px;
  color: #666;
  background: #e9ecef;
  padding: 2px 8px;
  border-radius: 4px;
}

.badge-recommended {
  font-size: 11px;
  background: #28a745;
  color: white;
  padding: 3px 8px;
  border-radius: 10px;
  font-weight: 500;
}

.alert-info {
  background: #d1ecf1;
  border: 1px solid #bee5eb;
  border-radius: 6px;
  padding: 12px;
  margin-top: 10px;
  color: #0c5460;
  font-size: 14px;
}
</style>
