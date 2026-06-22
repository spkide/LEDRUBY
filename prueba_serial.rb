# frozen_string_literal: true

puts "██╗     ███████╗██████╗     ██████╗ ██╗   ██╗██████╗ ██╗   ██╗"
puts "██║     ██╔════╝██╔══██╗    ██╔══██╗██║   ██║██╔══██╗╚██╗ ██╔╝"
puts "██║     █████╗  ██║  ██║    ██████╔╝██║   ██║██████╔╝ ╚████╔╝ "
puts "██║     ██╔══╝  ██║  ██║    ██╔══██╗██║   ██║██╔══██╗  ╚██╔╝  "
puts "███████╗███████╗██████╔╝    ██║  ██║╚██████╔╝██████╔╝   ██║   "
puts "╚══════╝╚══════╝╚═════╝     ╚═╝  ╚═╝ ╚═════╝ ╚═════╝    ╚═╝   "

puts "=========================================================="
puts "  ✨ ARDUINO CONTROL PANEL v2.0 - SCRIPT MEJORADO ✨   "
puts "=========================================================="

begin
  require 'rubyserial'
  USING_RUBYSERIAL = true
rescue LoadError
  begin
    require 'serialport'
    USING_RUBYSERIAL = false
  rescue LoadError
    puts "\n❌ Error: No se encontró ninguna gema para comunicación serie."
    puts "Instálala ejecutando: gem install rubyserial"
    gets
    exit
  end
end

print "🔌 Introduce el puerto de tu Arduino (Enter para /dev/ttyUSB0): "
com_port = gets.chomp.strip
com_port = "/dev/ttyUSB0" if com_port.empty?
com_port = com_port.upcase if com_port.downcase.start_with?('com')

puts "\n🛰️  Abriendo conexión con #{com_port} a 9600 baudios..."
begin
  if USING_RUBYSERIAL
    sp = Serial.new(com_port, 9600, timeout: 500)
  else
    sp = SerialPort.new(com_port, 9600, 8, 1, SerialPort::NONE)
    sp.read_timeout = 500
  end
  puts "✅ ¡Conectado con éxito! Esperando 2 segundos a que reinicie..."
  sleep 2
rescue => e
  puts "❌ Error al conectar: #{e.message}"
  puts "Asegúrate de haber corrido el comando de usbipd en Windows."
  gets
  exit
end

# Método limpio para enviar datos y leer respuestas sin trabar la terminal
def enviar_comando(serial_obj, char)
  if USING_RUBYSERIAL
    serial_obj.write(char.to_s)
  else
    serial_obj.putc(char.to_s)
  end
  
  sleep 0.15
  
  response = USING_RUBYSERIAL ? serial_obj.read(64) : serial_obj.gets
  if response && !response.strip.empty?
    puts "📡 Arduino dice: ➜ #{response.strip}"
  end
rescue => e
  puts "⚠️  Error de comunicación: #{e.message}"
end

# --- MENÚ INTERACTIVO REPETIBLE ---
loop do
  puts "\n" + "─" * 58
  puts "  🕹️  PANEL DE CONTROL (Pin 13 + GND) "
  puts "─" * 58
  puts "  [1] 🟢 Encender LED"
  puts "  [0] 🔴 Apagar LED"
  puts "  [B] ⚡ Modo Blink (Parpadeo rápido 5 veces)"
  puts "  [S] 🆘 Enviar señal SOS en código Morse"
  puts "  [Q] 🚪 Salir y cerrar puerto"
  puts "─" * 58
  print "Selecciona una opción ➜ "
  
  input = gets.chomp.strip.downcase

  case input
  when '1', 'h'
    puts "\nEnviando: Encender..."
    enviar_comando(sp, '1')
  when '0', 'l'
    puts "\nEnviando: Apagar..."
    enviar_comando(sp, '0')
  when 'b'
    puts "\n⚡ Ejecutando modo Blink desde Ruby..."
    5.times do |i|
      print "\rParpadeo #{i + 1}/5..."
      enviar_comando(sp, '1')
      sleep 0.3
      enviar_comando(sp, '0')
      sleep 0.3
    end
    puts "\n✅ Secuencia Blink terminada."
  when 's'
    puts "\n🆘 Enviando SOS (3 cortos, 3 largos, 3 cortos)..."
    # S (Cortos)
    3.times { enviar_comando(sp, '1'); sleep 0.2; enviar_comando(sp, '0'); sleep 0.2 }
    sleep 0.4
    # O (Largos)
    3.times { enviar_comando(sp, '1'); sleep 0.6; enviar_comando(sp, '0'); sleep 0.2 }
    sleep 0.4
    # S (Cortos)
    3.times { enviar_comando(sp, '1'); sleep 0.2; enviar_comando(sp, '0'); sleep 0.2 }
    puts "✅ Señal SOS completada."
  when 'q', 'salir', 'exit'
    puts "\n🔌 Cerrando puerto serial..."
    sp.close if sp.respond_to?(:close)
    puts "👋 ¡Nos vemos, pa! Conexión cerrada de forma segura."
    break
  else
    puts "\n⚠️ Opción no reconocida de manera local, enviándola directo por si acaso..."
    enviar_comando(sp, input[0]) unless input.empty?
  end
end