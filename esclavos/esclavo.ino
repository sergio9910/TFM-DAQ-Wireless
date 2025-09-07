#include <WiFi.h>
#include <PubSubClient.h>
#include <ArduinoOTA.h>
#include "esp_wifi.h"

#define OUT_PIN 4
#define IN_PIN 34 
#define LED_PIN 2 

// --- CONFIGURACIÓN ESPECÍFICA DE CADA ESCLAVO ---
const int N = 2;  
const char* hostname = "ESP32_ESCLAVO2";  
// ------------------------------------------------

// WiFi
const char* ssid = "";
const char* password = "";

// MQTT
const char* mqtt_broker =""; //Aquí va la IP de la Raspberry o el dispositivo en el que esté
                             //corriendo el broker MQTT
const int mqtt_port = 1883;
const char* mqtt_user = "esp32_esclavo";
const char* mqtt_password = ""; //Aquí va la contraseña establecida desde el broker MQTT

WiFiClient espClient;
PubSubClient client(espClient);

char topic_order[32];
char topic_lectura[32];
char topic_salida[32];

// DEBUG serie condicional
#ifndef DEBUG
#define DEBUG 1
#endif

// Lectura de la medida (rango 0–100)
static inline int readvalue() {
  //Doble lectura rápida para estabilizar
  analogRead(IN_PIN);
  int rawValue = analogRead(IN_PIN);  // 0–4095
  return map(rawValue, 0, 4095, 0, 100);
}

// Callback cuando llega mensaje MQTT
void callback(char* topic, byte* payload, unsigned int length) {
#if DEBUG
  Serial.print("RX ["); Serial.print(topic); Serial.print("] ");
  for (unsigned int i = 0; i < length; i++) Serial.print((char)payload[i]);
  Serial.println();
#endif

  // Comparación de topics con C-strings (char) -> más eficiente que String
  if (strcmp(topic, topic_order) == 0) {
    int v = readvalue();  // 0–100
    char buf[6];          
    itoa(v, buf, 10);
    client.publish(topic_lectura, buf);  // QoS 0 por defecto
    return;
  }

  if (strcmp(topic, topic_salida) == 0) {
    char buf[8];
    unsigned int n = (length < sizeof(buf)-1) ? length : sizeof(buf)-1;
    memcpy(buf, payload, n);
    buf[n] = '\0';
    int valorPWM = atoi(buf);            // 0–255 esperado
    analogWrite(OUT_PIN, constrain(valorPWM, 0, 255));
#if DEBUG
    Serial.print("PWM: "); Serial.println(valorPWM);
#endif
  }
}

void Blink_LED(int Time_ms, int Times) {
  pinMode(2, OUTPUT);
  for (int i = 0; i < Times; i++) {
    digitalWrite(2, LOW);
    delay(Time_ms);
    digitalWrite(2, HIGH);
    delay(Time_ms);
  }
}

// Reconexión MQTT
void comprobar_MQTT_connect() {
  static unsigned long lastAttempt = 0;
  unsigned long now = millis();

  if (client.connected()) return;

  // Intento de reconexión cada 500 ms (sin bloquear)
  if (now - lastAttempt > 500) {
    lastAttempt = now;
    if (client.connect(hostname, mqtt_user, mqtt_password)) {
      client.subscribe(topic_order,  0);
      client.subscribe(topic_salida, 0);
      digitalWrite(LED_PIN, HIGH);           // LED fijo al conectar
    } else {
      digitalWrite(LED_PIN, !digitalRead(LED_PIN)); // parpadeo sin delay mientras intenta
    }
  }
}

void setup() {
  Serial.begin(115200);
  pinMode(OUT_PIN, OUTPUT);
  pinMode(IN_PIN, INPUT);
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);

  // Wi-Fi: latencia/jitter bajos
  WiFi.persistent(false);
  WiFi.mode(WIFI_STA);
  WiFi.setSleep(false);
  esp_wifi_set_ps(WIFI_PS_NONE);
  WiFi.setHostname(hostname);
  WiFi.setAutoReconnect(true);

  Serial.print("Conectando a WiFi...");
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    Blink_LED(100, 1);
    delay(200);
    Serial.print(".");
  }
  Serial.println("\nWiFi conectado");

  // TCP_NODELAY (evita Nagle)
  espClient.setNoDelay(true);

  // OTA
  ArduinoOTA.setHostname(hostname);
  ArduinoOTA.setPassword("tfm");
  ArduinoOTA.begin();
  Serial.println("OTA lista");

  Blink_LED(150, 3);

  // MQTT
  client.setServer(mqtt_broker, mqtt_port);
  client.setCallback(callback);
  client.setKeepAlive(15);
  client.setSocketTimeout(2);

  // Precomponer topics sin usar String
  snprintf(topic_order,   sizeof(topic_order),   "esclavo/%d/orden",   N);
  snprintf(topic_lectura, sizeof(topic_lectura), "esclavo/%d/lectura", N);
  snprintf(topic_salida,  sizeof(topic_salida),  "esclavo/%d/salida",  N);

  Serial.print("Conectando a broker MQTT...");
  while (!client.connected()) {
    if (client.connect(hostname, mqtt_user, mqtt_password)) {
      Serial.println("¡MQTT conectado!");
    } else {
      Blink_LED(300, 1);
      Serial.print("Fallo rc="); Serial.print(client.state());
      Serial.println(" reintento en 0.3s");
      delay(300);
    }
  }

  // Suscripciones QoS 0 explícitas
  client.subscribe(topic_order,  0);
  client.subscribe(topic_salida, 0);

  digitalWrite(LED_PIN, HIGH);
}

void loop() {
  ArduinoOTA.handle();

  comprobar_MQTT_connect();

  client.loop();                     // procesado MQTT frecuente
}
