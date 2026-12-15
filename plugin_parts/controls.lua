function GetControls(props)
  local srcCount = props["Source Count"].Value
  local dstCount = props["Destination Count"].Value
  local ctrls = {}

  local controls = {
    { Name = "source_select", ControlType = "Button", ButtonType = "Toggle", Count = srcCount, UserPin = true, PinStyle = "Both" },
    { Name = "source_name", ControlType = "Text", Count = srcCount, UserPin = true, PinStyle = "Both" },
    { Name = "source_label", ControlType = "Indicator", IndicatorType = "Text", Count = srcCount, UserPin = true, PinStyle = "Output" },
    { Name = "source_button_label", ControlType = "Text", Count = srcCount, UserPin = true, PinStyle = "Both" },
    { Name = "source_matrix_input", ControlType = "Knob", ControlUnit = "Integer", Min = 0, Max = 999, Count = srcCount, UserPin = true, PinStyle = "Both" },
    { Name = "source_has_secondary_output", ControlType = "Button", ButtonType = "Toggle", Count = srcCount, UserPin = true, PinStyle = "Both" },
    { Name = "source_secondary_output", ControlType = "Knob", ControlUnit = "Integer", Min = 0, Max = srcCount, Count = srcCount, UserPin = true, PinStyle = "Both" },
    { Name = "source_secondary_output_destination", ControlType = "Text", Count = srcCount, UserPin = true, PinStyle = "Both" },
    { Name = "source_visible", ControlType = "Button", ButtonType = "Toggle", Count = srcCount, UserPin = true, PinStyle = "Both", DefaultValue = 1 },
    { Name = "source_selected", ControlType = "Knob", ControlUnit = "Integer", Min = 0, Max = srcCount, UserPin = true, PinStyle = "Output" },
    { Name = "source_selected_matrix_input", ControlType = "Knob", ControlUnit = "Integer", Min = 0, Max = 999, UserPin = true, PinStyle = "Output" },

    { Name = "destination_name", ControlType = "Text", Count = dstCount, UserPin = true, PinStyle = "Both" },
    { Name = "destination_label", ControlType = "Indicator", IndicatorType = "Text", Count = dstCount, UserPin = true, PinStyle = "Output" },
    { Name = "destination_button_label", ControlType = "Text", Count = dstCount, UserPin = true, PinStyle = "Both" },
    { Name = "destination_visible", ControlType = "Button", ButtonType = "Toggle", Count = dstCount, UserPin = true, PinStyle = "Both", DefaultValue = 1 },
    { Name = "destination_to_follow_enabled", ControlType = "Button", ButtonType = "Toggle", Count = dstCount, UserPin = true, PinStyle = "Both" },
    { Name = "destination_to_follow", ControlType = "Knob", ControlUnit = "Integer", Min = 0, Max = dstCount, Count = dstCount, UserPin = true, PinStyle = "Both" },
    { Name = "destination_auto_route_ignore", ControlType = "Button", ButtonType = "Toggle", Count = dstCount, UserPin = true, PinStyle = "Both" },
    { Name = "send_to_destination", ControlType = "Button", ButtonType = "Momentary", Count = dstCount, UserPin = true, PinStyle = "Both" },
    { Name = "send_to_destination_value", ControlType = "Knob", ControlUnit = "Integer", Min = 0, Max = 999, Count = dstCount, UserPin = true, PinStyle = "Both" },
    { Name = "send_to_destination_name", ControlType = "Indicator", IndicatorType = "Text", Count = dstCount, UserPin = true, PinStyle = "Output" },
    { Name = "send_to_destination_os", ControlType = "Indicator", IndicatorType = "Led", Count = dstCount, UserPin = true, PinStyle = "Output" },

    { Name = "enable_auto_routing", ControlType = "Button", ButtonType = "Toggle", UserPin = true, PinStyle = "Both", DefaultValue = 1 },
    { Name = "use_system_off_trigger", ControlType = "Button", ButtonType = "Toggle", UserPin = true, PinStyle = "Both" },
    { Name = "system_off_triggered", ControlType = "Button", ButtonType = "Momentary", UserPin = true, PinStyle = "Both" },
    { Name = "system_off_route_value", ControlType = "Knob", ControlUnit = "Integer", Min = 0, Max = srcCount, UserPin = true, PinStyle = "Both" },

    { Name = "debug_printing", ControlType = "Button", ButtonType = "Toggle", Count = 5, UserPin = true, PinStyle = "Both" },
  }

  for _, control in pairs(controls) do
    table.insert(ctrls, control)
  end

  return ctrls
end
