#!/usr/bin/env ruby
# frozen_string_literal: true

require "cfpropertylist"

path = File.expand_path("~/Library/Application Support/Loopback/Devices.plist")
abort("Loopback configuration is missing") unless File.file?(path)
plist = CFPropertyList::List.new(file: path)
devices = CFPropertyList.native_types(plist.value).fetch("modelItems", [])

find_device = ->(name) { devices.find { |device| device["name"] == name } || abort("Missing Loopback device: #{name}") }
find_source = ->(device, name) { device.fetch("patchSubModels", []).find { |source| source["name"] == name } }

service = find_device.call("LC Service Send")
record = find_device.call("LC Program Record")
zoom_return = find_device.call("LC Zoom Return")

service_ducked = find_source.call(service, "LC Ducked Music")
abort("LC Service Send is missing active LC Ducked Music") unless service_ducked && service_ducked["enabled"] && !service_ducked["volumeMuted"]
service_processed = find_source.call(service, "LC Processed Mic")
abort("Direct LC Processed Mic must remain muted in LC Service Send") if service_processed && !service_processed["volumeMuted"]
service_zoom = find_source.call(service, "zoom.us")
abort("Zoom return must never feed LC Service Send") if service_zoom && service_zoom["enabled"] && !service_zoom["volumeMuted"]

record_ducked = find_source.call(record, "LC Ducked Music")
abort("LC Program Record is missing active LC Ducked Music") unless record_ducked && record_ducked["enabled"] && !record_ducked["volumeMuted"]
record_processed = find_source.call(record, "LC Processed Mic")
abort("Direct LC Processed Mic must remain muted in LC Program Record") if record_processed && !record_processed["volumeMuted"]
abort("LC Zoom Return must never monitor LC Service Send") if zoom_return.fetch("monitorSubModels", []).any? { |monitor| monitor["name"] == "LC Service Send" && monitor["enabled"] }

puts "Loopback production route valid: one combined Zoom send, no duplicate microphone, no Zoom return loop."

