# Script para configurar port forwarding do Windows para WSL
# Execute como Administrador

Write-Host "=========================================="
Write-Host "   Configurando Port Forwarding WSL"
Write-Host "=========================================="
Write-Host ""

# Obtem o IP do WSL
$wslIP = (wsl hostname -I).Trim()
Write-Host "IP do WSL detectado: $wslIP"

# Portas que precisam ser encaminhadas
$ports = @(3001, 1883, 8086)

Write-Host ""
Write-Host "Configurando redirecionamento de portas..."
Write-Host ""

foreach ($port in $ports) {
    Write-Host "Porta $port..."
    
    # Remove regra anterior se existir
    netsh interface portproxy delete v4tov4 listenport=$port listenaddress=0.0.0.0 | Out-Null
    
    # Adiciona nova regra
    netsh interface portproxy add v4tov4 listenport=$port listenaddress=0.0.0.0 connectport=$port connectaddress=$wslIP
    
    # Adiciona regra no firewall se nao existir
    $ruleName = "WSL Port $port"
    $existingRule = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
    
    if ($null -eq $existingRule) {
        New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -LocalPort $port -Protocol TCP -Action Allow | Out-Null
        Write-Host "  OK Firewall configurado"
    }
    
    Write-Host "  OK Redirecionamento configurado: 0.0.0.0:${port} -> ${wslIP}:${port}"
}

Write-Host ""
Write-Host "=========================================="
Write-Host "   OK Configuracao concluida!"
Write-Host "=========================================="
Write-Host ""
Write-Host "Portas redirecionadas:"
Write-Host "  3001 - Backend API"
Write-Host "  1883 - MQTT Broker"
Write-Host "  8086 - InfluxDB"
Write-Host ""
Write-Host "Para verificar as regras:"
Write-Host "  netsh interface portproxy show all"
Write-Host ""
Write-Host "Para remover as regras:"
Write-Host "  netsh interface portproxy reset"
Write-Host ""
