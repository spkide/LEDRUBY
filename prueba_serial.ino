/*
  Prueba 1: Control de LED desde Ruby por Puerto Serie
  Enciende o apaga el LED integrado (Pin 13) del Arduino Uno.
*/

const int LED_PIN = 13; // LED integrado en el Arduino Uno (Pin 13)

void setup() {
  // Inicializamos el puerto serie a 9600 baudios
  Serial.begin(9600);
  
  // Configuramos el pin del LED como salida
  pinMode(LED_PIN, OUTPUT);
  
  // Aseguramos que empiece apagado
  digitalWrite(LED_PIN, LOW);
}

void loop() {
  // Verificamos si hay datos disponibles en el puerto serie
  if (Serial.available() > 0) {
    char command = Serial.read(); // Leer un carácter
    
    if (command == 'H' || command == '1') {
      digitalWrite(LED_PIN, HIGH); // Encender LED
      Serial.println("LED ENCENDIDO");
    } 
    else if (command == 'L' || command == '0') {
      digitalWrite(LED_PIN, LOW); // Apagar LED
      Serial.println("LED APAGADO");
    }
    else if (command == '\n' || command == '\r') {
      // Ignorar saltos de línea y retornos de carro
    }
    else {
      Serial.print("Comando no reconocido: ");
      Serial.println(command);
    }
  }
}
