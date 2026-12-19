#!/usr/bin/env ruby
# frozen_string_literal: true

require "socket"
require "fileutils"
require "time"

PORT = 7456
OSC_HOST = ENV.fetch("FARRAGO_OSC_HOST", "10.0.0.28")
SET_UUID = "4C435344-5052-4F44-5543-54494F4E0001"
STATE_DIR = File.expand_path("~/Library/Application Support/Le Cri Du Soir/spots")
PID_FILE = File.join(STATE_DIR, "controller.pid")
STATUS_FILE = File.join(STATE_DIR, "status")
EVENT_LOG = File.join(STATE_DIR, "controller-events.log")
SPOT_SECONDS = 32
REPEAT_SECONDS = 240
LEGACY_STOP = File.expand_path("~/Library/Application Support/Le Cri Du Soir/Spots Runtime/Stop-Spots.command")

TILES = {
  "worship" => "4C435354-0001-4000-8000-000000000001",
  "lundi" => "4C435354-0002-4000-8000-000000000002",
  "mardi" => "4C435354-0003-4000-8000-000000000003",
  "mercredi" => "4C435354-0004-4000-8000-000000000004",
  "jeudi" => "4C435354-0005-4000-8000-000000000005",
  "vendredi" => "4C435354-0006-4000-8000-000000000006",
  "iep" => "4C435354-0007-4000-8000-000000000007",
  "start" => "4C435354-0008-4000-8000-000000000008",
  "end" => "4C435354-0009-4000-8000-000000000009"
}.freeze

WEEKDAYS = { 1 => "lundi", 2 => "mardi", 3 => "mercredi", 4 => "jeudi", 5 => "vendredi" }.freeze

def osc_string(value)
  raw = value.b + "\0"
  raw + ("\0" * ((4 - raw.bytesize % 4) % 4))
end

def send_osc(address)
  # Farrago trigger endpoints require an OSC integer argument of 1.
  packet = osc_string(address) + osc_string(",i") + [1].pack("N")
  UDPSocket.new.tap do |socket|
    socket.send(packet, 0, OSC_HOST, PORT)
    socket.close
  end
end

def process_alive?(pid)
  Process.kill(0, pid)
  true
rescue Errno::ESRCH
  false
rescue Errno::EPERM
  true
end

def stop_existing_controller
  return unless File.file?(PID_FILE)

  pid = Integer(File.read(PID_FILE).strip, exception: false)
  if pid && pid != Process.pid
    begin
      Process.kill("TERM", pid)
      20.times do
        break unless process_alive?(pid)
        sleep 0.05
      end
      Process.kill("KILL", pid) if process_alive?(pid)
    rescue Errno::ESRCH, Errno::EPERM
      nil
    end
  end
  FileUtils.rm_f(PID_FILE)
end

def stop_legacy_audio
  system(LEGACY_STOP, out: File::NULL, err: File::NULL) if File.executable?(LEGACY_STOP)
end

def start_spot_loop(day)
  FileUtils.mkdir_p(STATE_DIR)
  stop_legacy_audio
  stop_existing_controller
  send_osc("/transport/stopAll")

  File.write(PID_FILE, "#{Process.pid}\n")
  File.write(STATUS_FILE, "starting|#{day}|farrago\n")

  stopping = false
  cleanup = proc do
    next if stopping
    stopping = true
    owns_controller = File.file?(PID_FILE) && File.read(PID_FILE).strip == Process.pid.to_s
    send_osc("/transport/stopAll") rescue nil if owns_controller
    if owns_controller
      FileUtils.rm_f(PID_FILE)
      FileUtils.rm_f(STATUS_FILE)
    end
    exit
  end
  Signal.trap("TERM", &cleanup)
  Signal.trap("INT", &cleanup)

  send_osc("/set/#{SET_UUID}/select")
  sleep 0.3
  send_osc("/tile/#{TILES.fetch("worship")}/play")
  File.write(STATUS_FILE, "background|#{day}|farrago\n")
  sleep 2

  loop do
    send_osc("/tile/#{TILES.fetch(day)}/play")
    File.open(EVENT_LOG, "a") { |file| file.puts("#{Time.now.iso8601} spot-start #{day}") }
    File.write(STATUS_FILE, "spot|#{day}|#{SPOT_SECONDS}\n")
    sleep SPOT_SECONDS
    send_osc("/tile/#{TILES.fetch(day)}/fadeOut")
    wait_seconds = REPEAT_SECONDS - SPOT_SECONDS
    File.open(EVENT_LOG, "a") { |file| file.puts("#{Time.now.iso8601} spot-stop #{day}; next-in #{wait_seconds}") }
    File.write(STATUS_FILE, "waiting|#{day}|#{wait_seconds}\n")
    sleep wait_seconds
  end
end

command = (ARGV.shift || "").downcase

if command == "today"
  command = WEEKDAYS[Time.now.wday]
  abort("Spot Today is available Monday through Friday.") unless command
end

start_spot_loop(command) if WEEKDAYS.value?(command) || command == "iep"

if TILES.key?(command)
  send_osc("/set/#{SET_UUID}/select")
  sleep 0.3
end

address = case command
          when "select"
            "/set/#{SET_UUID}/select"
          when "stop", "stop-all", "off"
            stop_existing_controller
            stop_legacy_audio
            "/transport/stopAll"
          when "worship"
            stop_existing_controller
            stop_legacy_audio
            send_osc("/transport/stopAll")
            sleep 0.2
            "/tile/#{TILES.fetch("worship")}/play"
          when "start", "end"
            stop_existing_controller
            stop_legacy_audio
            send_osc("/transport/stopAll")
            sleep 0.2
            "/tile/#{TILES.fetch(command)}/play"
          when *TILES.keys
            "/tile/#{TILES.fetch(command)}/play"
          else
            abort("Use: select, worship, today, lundi, mardi, mercredi, jeudi, vendredi, iep, start, end, stop")
          end

send_osc(address)
puts "Farrago command sent: #{command}"

