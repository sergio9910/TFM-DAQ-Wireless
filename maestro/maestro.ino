#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoOTA.h>
#include "esp_wifi.h"

#define NUM_ESCLAVOS 2
#define LED_PIN 2   // LED interno ESP32

// Configuración WiFi

const char* ssid = "";
const char* password = "";


// Configuración MQTT
 
const char* mqtt_broker = ""; //aquí va la dirección IP del dispositivo que ejecuta el broker MQTT

const int mqtt_port = 1883;
const char* mqtt_user = "esp32_maestro";
const char* mqtt_pass = ""; //se debe introducir la contraseña establecida desde el broker MQTT
const char* client_id = "ESP32_MAESTRO";

// Cliente WiFi y MQTT
WiFiClient espClient;
PubSubClient client(espClient);

char topic_lectura[NUM_ESCLAVOS][32];
char topic_salida [NUM_ESCLAVOS][32];
char topic_orden  [NUM_ESCLAVOS][32];

// ESTADO DE LECTURAS 
volatile bool nuevaLectura[NUM_ESCLAVOS] = {false};
volatile int  lecturas_val[NUM_ESCLAVOS] = {0};

void Blink_LED(int Time_ms, int Times) {
  pinMode(LED_PIN, OUTPUT);
  for (int i = 0; i < Times; i++) {
    digitalWrite(LED_PIN, LOW);
    delay(Time_ms);
    digitalWrite(LED_PIN, HIGH);
    delay(Time_ms);
  }
}

//  CALLBACK MQTT 
void callback(char* topic, byte* payload, unsigned int length) {
  for (int i = 0; i < NUM_ESCLAVOS; i++) {
    if (strcmp(topic, topic_lectura[i]) == 0) {
      // Copiamos el payload en un buffer seguro y lo convertimos a int
      char buf[8];
      unsigned int n = (length < sizeof(buf)-1) ? length : sizeof(buf)-1;
      memcpy(buf, payload, n);
      buf[n] = '\0';
      lecturas_val[i] = atoi(buf);
      nuevaLectura[i] = true;
      return;
    }
  }
}

//  MQTT AUX 
static inline void subscribe_all_qos0() {
  for (int i = 0; i < NUM_ESCLAVOS; i++) {
    client.subscribe(topic_lectura[i], 0);   // QoS 0 explícito
  }
}

void comprobar_MQTT_connect() {
  static unsigned long lastAttempt = 0;   // último intento de conexión
  unsigned long now = millis();

  // Si ya está conectado, no hay nada que hacer
  if (client.connected()) return;

  // Intentamos reconectar cada 500 ms
  if (now - lastAttempt > 500) {
    lastAttempt = now;
    if (client.connect(client_id, mqtt_user, mqtt_pass)) {
      subscribe_all_qos0();               // volver a suscribirse
      digitalWrite(LED_PIN, HIGH);        // LED encendido si está conectado
    } else {
      digitalWrite(LED_PIN, !digitalRead(LED_PIN)); // parpadeo mientras está caído
    }
  }
}

// SETUP 
void setup() {
  Serial.begin(115200);            // serie solo para comunicación con MATLAB

  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);

  // Wi-Fi orientado a latencia baja/estable
  WiFi.persistent(false);          
  WiFi.mode(WIFI_STA);             
  WiFi.setSleep(false);            
  esp_wifi_set_ps(WIFI_PS_NONE);   
  WiFi.setHostname(client_id);
  WiFi.setAutoReconnect(true);

  WiFi.begin(ssid, password);
  unsigned long t0 = millis();
  while (WiFi.status() != WL_CONNECTED) {
    Blink_LED(100, 1);
    delay(200);
  }

  espClient.setNoDelay(true);      // evita Nagle (salida inmediata de paquetes)

  // OTA
  ArduinoOTA.setHostname(client_id);
  ArduinoOTA.setPassword("tfm");
  ArduinoOTA.begin();

  // MQTT
  client.setServer(mqtt_broker, mqtt_port);
  client.setCallback(callback);
  client.setKeepAlive(15);         // pings cada 15 s si está ocioso
  client.setSocketTimeout(2);      // corta sockets colgados rápido

  // Preconstruir topics sin usar String (C-string más eficiente)
  for (int i = 0; i < NUM_ESCLAVOS; i++) {
    snprintf(topic_lectura[i], sizeof(topic_lectura[i]), "esclavo/%d/lectura", i + 1);
    snprintf(topic_salida [i], sizeof(topic_salida [i]),  "esclavo/%d/salida",  i + 1);
    snprintf(topic_orden  [i], sizeof(topic_orden  [i]),   "esclavo/%d/orden",   i + 1);
  }

  while (!client.connected()) {
    Blink_LED(300, 1);
    client.connect(client_id, mqtt_user, mqtt_pass);
    delay(300);
  }
  subscribe_all_qos0();            // suscribir una vez con QoS 0

  digitalWrite(LED_PIN, HIGH);
}

//  LOOP 
void loop() {
  ArduinoOTA.handle();
  client.loop();
  comprobar_MQTT_connect();         // reconexión ágil si cae el enlace

  if (Serial.available() > 0) {
    uint8_t comando = Serial.read();

    if (comando == 64) {  // DAQ_Write
      while (Serial.available() < NUM_ESCLAVOS) {
        client.loop();             // atiende MQTT mientras esperas
      }
      for (int i = 0; i < NUM_ESCLAVOS; i++) {
        int valor = Serial.read();             // 0..255
        char valorChar[4]; 
        itoa(valor, valorChar, 10);
        client.publish(topic_salida[i], valorChar);  // QoS 0
      }
    }

    if (comando == 128) {  // DAQ_Read
      for (int i = 0; i < NUM_ESCLAVOS; i++) {
        nuevaLectura[i] = false;
        client.publish(topic_orden[i], "Leer");
      }

      unsigned long t0 = millis();
      while (millis() - t0 < 2000) {
        client.loop();
        bool todas = true;
        for (int i = 0; i < NUM_ESCLAVOS; i++) {
          if (!nuevaLectura[i]) { todas = false; break; }
        }
        if (todas) break;
      }

      for (int i = 0; i < NUM_ESCLAVOS; i++) {
        int valor = nuevaLectura[i] ? lecturas_val[i] : -1;
        Serial.println(valor);     // salida al puerto serie para MATLAB
      }
    }
  }
}