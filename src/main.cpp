#include <Trabalho.hpp>


// Tasks de configuracao, sensoriamento e afins -----------------------
TaskHandle_t connectTask;
TaskHandle_t sensorsTask;
TaskHandle_t actuatorsTask;
void connectionVoid(void * pvParameters);
void sensorsVoid(void * pvParameters);
void actuatorsVoid(void * pvParameters);


// ==============================================================
void setup() {
  if (initESP()) {
    Serial.println("Erro na inicializacao do ESP. Reiniciando...");
    ESP.restart();
  }

  xTaskCreatePinnedToCore(
                    connectionVoid,   /* Task function. */
                    "Connecting",     /* name of task. */
                    10000,            /* Stack size of task */
                    NULL,             /* parameter of the task */
                    1,                /* priority of the task */
                    &connectTask,     /* Task handle to keep track of created task */
                    0);               /* pin task to core 0 */                  
  delay(500); 

  xTaskCreatePinnedToCore(
                    sensorsVoid,    /* Task function. */
                    "Sensing",      /* name of task. */
                    10000,          /* Stack size of task */
                    NULL,           /* parameter of the task */
                    1,              /* priority of the task */
                    &sensorsTask,   /* Task handle to keep track of created task */
                    1);             /* pin task to core 1 */
    delay(500);
}


void connectionVoid( void * pvParameters ){
  for (;;) {
    // Verifica conexão MQTT e reconecta se necessário (sem limite de tentativas no loop)
    
    if (!MQTT.connected()) {
      Serial.println("MQTT desconectado. Tentando reconectar...");  
      bool attempt = reconnectMQTT(mqttConfig, 0); // 0 = tentativas infinitas no loop
        if (!attempt) {
            Serial.println("Erro desconhecido ao reconectar ao MQTT no loop");
            continue;
        }
    }

    // Envia ping MQTT apenas a cada PING_INTERVAL (30s)
    unsigned long now = millis();
    if (now - lastPing >= PING_INTERVAL) {
        lastPing = now;
        publishHeartbeatMQTT();
    }

    MQTT.loop();
    delay(200);
  }
}

//Task2code: blinks an LED every 700 ms
void sensorsVoid( void * pvParameters ){
  Serial.print("sensorsTask running on core ");
  Serial.println(xPortGetCoreID());
  bool ledState = LOW;

  for(;;){
    delay(1000);
    ledState = !ledState;
    digitalWrite(2, ledState);
  }

}


void loop() {  
}

