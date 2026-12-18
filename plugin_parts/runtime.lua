if Controls then

  print(string.format("Plugin: %s | Initializing...", GetPrettyName()))

  --- GLOBAL VARS

  --- ERROR 

  -- constant values
  FATAL = "FATAL"
  WARN = "WARN"
  DEBUG = "DEBUG"
  ERROR = "ERROR"
  INFO = "INFO"

  -- defines error levels for printing messages
  ErrorLevels = { Fatal = FATAL, Warning = WARN, Debug = DEBUG, Error = ERROR, Info = INFO }
  -- allows you to filter what error messages will be printed
  ErrorPrint  = { DEBUG = false, INFO = true, WARN = true, ERROR = true, FATAL = true }
  -- maps the error buttons to the appropriate messaging level
  ErrorBtns   = { [1] = DEBUG, [2] = INFO, [3] = WARN, [4] = ERROR, [5] = FATAL }

  LineFeedCustomCharacter = "\\r"

  -- INITIAL RUNTIME

  -- allows for bypass of the initial handling stage for debugging
  EnableInitialHandling = true
  Startup = false

  --- RUNTIME

  -- tracks the selected source
  SelectedSource = 0
  -- tracks the desired auto-route source destinations for the secondary output of a source
  SecondaryOutputAutoRouteSourceDestinations = {}
  -- tracks the current value of a sources secondary output so the controls can be re-enabled when changed at runtime
  PriorSecondaryOutputTracker = {}
  -- allow logic to convert what input is what source
  InputSourceMap = {}
  -- store the destinations following a specific destination parent
  FollowDestinationTracker = {}
  -- store a prior desired parent so that the child can be removed without searching the whole table
  PriorParentFollowDestinationTracker = {}

  function SearchTable(array, value)
    local result = nil

    if type(array) == "table" then
      for index, object in pairs(array) do
        if value == object then
          result = index
          Message("SearchTable", ErrorLevels.Debug, string.format("found value %d @ index %d in provided array", value, index))
          break
        end
      end
    else
      Message("SearchTable", ErrorLevels.Error, "object provided is not table!")
    end

    return result
  end

  function UnfollowDestination(parent, child)
    if parent ~= nil then
      if parent ~= 0 and parent <= #Controls.destination_name then
        local children = FollowDestinationTracker[parent]

        if children ~= nil and type(children) == "table" then
          local index = SearchTable(children, child)
          if index then 
            local removed = table.remove(children, index) 
            Message("UnfollowDestination", ErrorLevels.Debug, string.format("removed child %d from parent destination %d [%s]", removed, parent, Controls.destination_name[parent].String))
          end
          FollowDestinationTracker[parent] = children
          PriorParentFollowDestinationTracker[child] = 0

          Message("UnfollowDestination", ErrorLevels.Debug, string.format("attempt to unfollow parent destination %d [%s]", parent, Controls.destination_name[parent].String))
        else
          Message("UnfollowDestination", ErrorLevels.Debug, string.format("cannot unfollow parent destination %d [%s] -> no children exist!", parent, Controls.destination_name[parent].String))
        end
      else
        Message("UnfollowDestination", ErrorLevels.Warning, string.format("cannot unfollow destination %d -> invalid!", parent))
      end
    else
      Message("UnfollowDestination", ErrorLevels.Warning, string.format("cannot unfollow destination nil -> invalid!", parent))
    end
  end

  function FollowDestination(parent, child)
    --unfollow any previous destination
    UnfollowDestination(parent, child)

    if parent ~= 0 and parent <= #Controls.destination_name then
      if FollowDestinationTracker[parent] == nil then
        Message("FollowDestination", ErrorLevels.Info, string.format("creating table to store children following destination %d [%s]", parent, Controls.destination_name[parent].String))
        FollowDestinationTracker[parent] = { child }
      else
        Message("FollowDestination", ErrorLevels.Debug, string.format("destination %d [%s] currently has %d children following it", parent, Controls.destination_name[parent].String, #FollowDestinationTracker[parent]))
        local children = FollowDestinationTracker[parent]
        table.insert(children, child)
        FollowDestinationTracker[parent] = children
        --store the prior parent in the table for later use
        PriorParentFollowDestinationTracker[child] = parent
        Message("FollowDestination", ErrorLevels.Debug, string.format("destination %d [%s] now has %d children following it", parent, Controls.destination_name[parent].String, #FollowDestinationTracker[parent]))
      end
    else
      Message("UnfollowDestination", ErrorLevels.Warning, string.format("destination %d invalid!", parent))
    end
  end

  --- CONTROL EVENT HANDLERS
  function OnDestinationToFollowEnableChanged(index, enabled)
    local name = Controls.destination_name[index].String
    Message('OnDestinationToFollowEnableChanged', ErrorLevels.Debug, string.format("destination %d [%s] should follow another = %s", index, name, tostring(enabled.Boolean)))

    Controls.destination_to_follow[index].IsDisabled = not enabled.Boolean
    Controls.destination_auto_route_ignore[index].IsDisabled = enabled.Boolean

    if enabled.Boolean then
      FollowDestination(Controls.destination_to_follow[index].Value, index)
    else
      UnfollowDestination(PriorParentFollowDestinationTracker[index], index)
    end
  end

  function OnDestinationToFollowChanged(index, follow)
    local name = Controls.destination_name[index].String

    if follow.Value ~= 0 then
      local following = Controls.destination_name[follow.Value].String
      Message('OnDestinationToFollowChanged', ErrorLevels.Debug, string.format("destination %d [%s] should follow -> destination %d [%s]", index, name, math.floor(follow.Value), following))
      FollowDestination(follow.Value, index)
    else
      Message('OnDestinationToFollowChanged', ErrorLevels.Debug, string.format("destination %d [%s] cannot follow -> destination %d", index, name, math.floor(follow.Value)))
      UnfollowDestination(PriorParentFollowDestinationTracker[index], index)
    end
  end

  function OnDestinationIgnoreAutoRouteSourceChanged(index, enabled)
    Message("OnDestinationIgnoreAutoRouteSourceChanged", ErrorLevels.Debug, string.format("destination %d force point source routing = %s", index, tostring(enabled.Boolean)))
    Controls.destination_to_follow_enabled[index].IsDisabled = enabled.Boolean
    Controls.destination_to_follow[index].IsDisabled = enabled.Boolean
  end

  function OnSourceSecondaryOutputDestinationsChanged(index, destinations)
    Message("OnSourceSecondaryOutputDestinationsChanged", ErrorLevels.Debug, string.format("source %d secondary output destinations changed = %s", index, destinations.String))
    --make sure we are using a new table
    SecondaryOutputAutoRouteSourceDestinations[index] = {}
    --reset the bg color until an error is thrown
    destinations.Color = "Black"

    for match in string.gmatch(destinations.String, "(%d+)") do
      local destination = tonumber(match)
      if destination <= #Controls.destination_name and destination ~= nil then
        local message = string.format("add destination %d [%s] for secondary output source = %d [%s]", destination, Controls.destination_name[destination].String, index, Controls.source_name[index].String)
        Message("OnSourceSecondaryOutputDestinationsChanged", ErrorLevels.Debug, message)
        --add items to the end of the table
        SecondaryOutputAutoRouteSourceDestinations[index][destination] = destination
      else
        destinations.Color = "Red"
        Message("OnSourceSecondaryOutputDestinationsChanged", ErrorLevels.Error, string.format("value %d out of range!", destination))
      end
    end
  end

  function OnSourceSecondaryOutputValueChanged(index, secondary)
    local value = math.floor(secondary.Value)
    Message("OnSourceSecondaryOutputValueChanged", ErrorLevels.Debug, string.format("source %d secondary output value changed = %s", index, value))

    SetSecondaryOutputControlsEnabled(PriorSecondaryOutputTracker[index], true)

    if Controls.source_has_secondary_output[index].Boolean then
      if value == index then
        Message("OnSourceSecondaryOutputValueChanged", ErrorLevels.Warning, "secondary output cannot be same value as source!")
        secondary.Value = 0
      else
        local enable = value == 0
        SetSecondaryOutputControlsEnabled(value, enable)
        if secondary.Value ~= 0 then
          Controls.source_secondary_output_destination[value].IsDisabled = false
        end
        PriorSecondaryOutputTracker[index] = value
      end
    end
  end

  function OnSourceHasSecondaryOutputChanged(index, enabled)
    Message("OnSourceHasSecondaryOutputChanged", ErrorLevels.Debug, string.format("source %d has secondary output = %s", index, tostring(enabled.Boolean)))
    Controls.source_secondary_output_destination[index].IsDisabled = enabled.Boolean
    Controls.source_secondary_output[index].IsDisabled = not enabled.Boolean
    Controls.source_secondary_output_destination[index].String = ''

    if not enabled.Boolean then
      local current = Controls.source_secondary_output[index].Value
      if current ~= nil and current ~= 0 then
        local secondary = Controls.source_name[current].String
        local primary = Controls.source_name[index].String
        Message("OnSourceHasSecondaryOutputChanged", ErrorLevels.Debug, string.format('clearing destinations for source %d [%s] currently defined secondary output source %d [%s]', index, primary, math.floor(current), secondary))
        Controls.source_secondary_output_destination[current].String = ''
      end
      Controls.source_secondary_output[index].Value = 0
      SetSecondaryOutputControlsEnabled(PriorSecondaryOutputTracker[index], true)
      PriorSecondaryOutputTracker[index] = 0
    end
  end

  function OnSourceVisibilityChanged(index, visible)
    local name = Controls.source_label[index].String
    local state = "invisible"
    if visible.Boolean then state = "visible" end
    Message("OnSourceVisibilityChanged", ErrorLevels.Info, string.format("source %d [%s] should now be %s", index, name, state))
    Controls.source_select[index].IsInvisible = not visible.Boolean
  end

  function OnSourceNameChanged(index, name)
    Message("OnSourceNameChanged", ErrorLevels.Debug, string.format("source %d name changed = %s", index, name.String))
    Controls.source_label[index].String = name.String

    for destination, object in pairs(Controls.send_to_destination_value) do
      local current = math.floor(object.Value)
      Message("OnSourceNameChanged", ErrorLevels.Debug, string.format("destinaton %d = input %d [%s]", destination, current, tostring(InputSourceMap[current])))
      if current <= #InputSourceMap then
        if index == InputSourceMap[current] then
          if destination <= #Controls.send_to_destination_name then
            Message("OnSourceNameChanged", ErrorLevels.Info, string.format("updating destination %d [%s] current source label -> %s", destination, Controls.destination_name[destination].String, name.String))
            Controls.send_to_destination_name[destination].String = name.String
          end
        end
      end
    end
  end

  function OnSourceButtonLabelChanged(index, label)
    local formattedLabel = string.gsub(label.String, LineFeedCustomCharacter, "\r")
    --print(formattedLabel)
    Controls.source_select[index].Legend = formattedLabel
  end

  function OnSourceSelected(index, btn)
    SetInterlocked(Controls.source_select, btn)
    SelectedSource = index
    Controls.source_selected.Value = SelectedSource

    if index <= #Controls.source_name and index ~= 0 then
      Controls.source_selected_matrix_input.Value = Controls.source_matrix_input[SelectedSource].Value
      Message("OnSourceSelected", ErrorLevels.Debug, string.format("source %d [%s] selected", index, Controls.source_name[index].String))
    else
      Controls.source_selected_matrix_input.Value = index
      Message("OnSourceSelected", ErrorLevels.Warning, string.format("source %d [none] selected", index))
    end

    AutoRouteSource(SelectedSource)
  end

  function OnSourceMatrixInputChanged(index, source)
    local input = math.floor(source.Value)
    local name = Controls.source_name[index].String

    if input ~= 0 then
      InputSourceMap[input] = index
      Message("OnSourceMatrixInputChanged", ErrorLevels.Debug, string.format("source %d [%s] located @ matrix input = %d", index, name, input))
    else
      Message("OnSourceMatrixInputChanged", ErrorLevels.Warning, string.format("source %d [%s] invalid matrix input = %d", index, name, input))
    end
  end

  function OnDestinationVisibilityChanged(index, visible)
    local name = Controls.destination_label[index].String
    local state = "invisible"
    if visible.Boolean then state = "visible" end
    Message("OnDestinationVisibilityChanged", ErrorLevels.Info, string.format("destination %d [%s] should now be %s", index, name, state))
    Controls.send_to_destination[index].IsInvisible = not visible.Boolean
    Message("OnDestinationVisibilityChanged", ErrorLevels.Info, string.format("destination %d [%s] current source label should now be %s", index, name, state))
    Controls.send_to_destination_name[index].IsInvisible = not visible.Boolean
  end

  function OnDestinationNameChanged(index, name)
    Message("OnDestinationNameChanged", ErrorLevels.Debug, string.format("destination %d name changed = %s", index, name.String))
    Controls.destination_label[index].String = name.String
  end

  function OnDestinationButtonLabelChanged(index, label)
    local formattedLabel = string.gsub(label.String, LineFeedCustomCharacter, "\r")
    --print(formattedLabel)
    Controls.send_to_destination[index].Legend = formattedLabel
  end

  function OnDestinationTouched(index, btn)
    Message("OnDestinationTouched", ErrorLevels.Debug, string.format("destination = %d", index))
    if btn.Boolean then
      RouteSource(SelectedSource, index)
    end
  end

  function OnDestinationInputChanged(index, dest)
    SetRouteSourceCurrentSourceText(index)
  end

  function OnSystemPowerOff(control)
    if control.Boolean then
      if Controls.use_system_off_trigger.Boolean then
        local v = math.floor(Controls.system_off_route_value.Value)
        local btn = nil
        if v > 0 and v <= #Controls.source_select then btn = Controls.source_select[v] end
        OnSourceSelected(v, btn)
        for destination, _ in pairs(Controls.send_to_destination) do
          RouteSource(v, destination)
        end
      end
    end
  end

  function OnUseSystemOffTriggerChanged(control)
    Message("OnUseSystemOffTriggerChanged", ErrorLevels.Info, string.format("use system off trigger = %s", tostring(control.Boolean)))
  end

  function OnSystemOffRouteValueChanged(control)
    if Controls.use_system_off_trigger.Boolean then
      Message("OnSystemOffRouteValueChanged", ErrorLevels.Info, string.format("matrix will route all destinations to input %d when system power off triggered", math.floor(control.Value)))
    end
  end

  function OnDebugMessagingChanged(index, obj)
    print(string.format("debugging level -> %d [%s] = %s", index, ErrorBtns[index], obj.String))
    local level = ErrorBtns[index]
    ErrorPrint[level] = obj.Boolean
  end

  --- OPERATIONAL METHODS
  function Route(input, output)
    Message("Route", ErrorLevels.Info, string.format("input %d -> output %d", input, output))
    
    Controls.send_to_destination_value[output].Value = input
    
    Message("Route", ErrorLevels.Debug, "send to destination led = on")
    
    Controls.send_to_destination_os[output].Boolean = true
    
    Timer.CallAfter(function()
      Controls.send_to_destination_os[output].Boolean = false
      Message("Route", ErrorLevels.Debug, "send to destination led = off")
    end, 0.25)

    SetRouteSourceCurrentSourceText(output)
  end

  function RouteFollowers(input, destination)
    local followers = FollowDestinationTracker[destination]

    if followers and type(followers) == "table" then
      for index, follower in pairs(followers) do
        if Controls.destination_to_follow_enabled[follower].Boolean then
          Message("RouteFollowers", ErrorLevels.Debug, string.format("parent destination [%d] -> causing input %d route to follower destination %d @ table index %d", destination, input, follower, index))
          Route(input, follower)
        else
          Message("RouteFollowers", ErrorLevels.Warning, string.format("destination [%d] -> following not enabled", destination, input, follower, index))
        end
      end
    end
  end

  function RouteSource(source, destination)
    local input = 0
    if destination ~= 0 then
      if source <= #Controls.source_name and source ~= 0 then
        input = Controls.source_matrix_input[source].Value
        Message("RouteSource", ErrorLevels.Info, string.format("source %d [%s] -> destination %d [%s]", source, Controls.source_name[source].String, destination, Controls.destination_name[destination].String))
      else
        input = source
        Message("RouteSource", ErrorLevels.Warning, string.format("source %d -> destination %d [%s]", source, destination, Controls.destination_name[destination].String))
      end

      Route(input, destination)
      RouteFollowers(input, destination)
    end
  end

  function SetRouteSourceCurrentSourceText(output)
    if output ~= 0 then
      local currentInput = math.floor(Controls.send_to_destination_value[output].Value)
      local source = InputSourceMap[currentInput]

      if source ~= nil and source ~= 0 then
        Message("SetRouteSourceCurrentSourceText", ErrorLevels.Debug, string.format("output %d: now showing -> input %d [source %d (%s)]", output, currentInput, source, Controls.source_name[source].String))
        Controls.send_to_destination_name[output].String = Controls.source_name[source].String
      else
        local name = string.format("Input %d", currentInput)
        if source == 0 then name = "None" end
        Message("SetRouteSourceCurrentSourceText", ErrorLevels.Warning, string.format("no source mapping for input -> %d", currentInput))
        Controls.send_to_destination_name[output].String = name
      end
    end
  end

  function AutoRouteSource(source)
    if Controls.enable_auto_routing.Boolean then
      Message("AutoRouteSource", ErrorLevels.Info, "starting routine")
      if SourceHasSecondaryOutput(source) then
        HandleSecondaryOutputAutoRouting(source)
      else
        HandleAutoRouting(source)
      end
    end
  end

  function SourceHasSecondaryOutput(source)
    if source ~= 0 and source ~= nil then
      return Controls.source_has_secondary_output[source].Boolean
    else
      return false
    end
  end

  function HandleAutoRouting(source)
    for destination, object in pairs(Controls.send_to_destination) do
      if not Controls.destination_auto_route_ignore[destination].Boolean then
        RouteSource(source, destination)
      end
    end
  end

  function HandleSecondaryOutputAutoRouting(source)
    local secondary = math.floor(Controls.source_secondary_output[source].Value)
    local secondaryName = Controls.source_name[secondary].String

    local name = Controls.source_name[source].String
    local message = string.format("starting loop for: secondary source %d [%s] -> primary source %d [%s]", secondary, secondaryName, source, name)

    Message("HandleSecondaryOutputAutoRouting", ErrorLevels.Info, message)

    local destinations = SecondaryOutputAutoRouteSourceDestinations[secondary]

    if destinations ~= nil then
      for destination, control in pairs(Controls.send_to_destination_value) do
        local potentialSecondaryDestination = destinations[destination]
        local finalDestination = destination
        local finalDestinationName = Controls.destination_name[destination].String
        local finalSource = source
        local finalSourceName = name
        local finalSourceTypeMessage = "Primary"

        if potentialSecondaryDestination ~= nil then
          finalDestination = potentialSecondaryDestination
          finalSource = secondary
          finalSourceName = secondaryName
          finalSourceTypeMessage = "Secondary"
        end

        RouteSource(finalSource, finalDestination)
      end
    end
  end

  function SetSecondaryOutputControlsEnabled(index, enabled)
    if index ~= nil then
      --reset all values to default
      if index ~= 0 then
        Message("SetSecondaryOutputControlsEnabled", ErrorLevels.Debug, string.format("enable source %d secondary output controls = %s", index, enabled))
        if not enabled then
          Controls.source_has_secondary_output[index].Boolean = false
          if not Startup then Controls.source_secondary_output_destination[index].String = "" end
          Controls.source_secondary_output[index].Value = 0
        end
        --set the control enable / disable status
        Controls.source_has_secondary_output[index].IsDisabled = not enabled
        local disable = not (enabled and Controls.source_has_secondary_output[index].Boolean)
        --print(string.format('%s // %s = %s', not enabled, Controls.source_has_secondary_output[index].Boolean, disable))
        Controls.source_secondary_output[index].IsDisabled = disable
      end
    end
  end

  --- HELPERS

  function Message(func, level, message)
    if ErrorPrint[level] then print(string.format("%s: [%s] -> %s", func, level, message)) end
  end

  function SetInterlocked(array, obj)
    if type(array) == "table" then
      for _, object in pairs(array) do
        object.Boolean = object == obj
      end
    else
      Message("SetInterlocked", ErrorLevels.Fatal, "cannot loop through non-table object")
    end
  end

  function SubscribeArray(array, func)
    if type(array) == "table" then
      for index, object in pairs(array) do
        --attach event handler
        object.EventHandler = function(o)
          --make sure some dummy actually defined a function
          if func ~= nil then
            func(index, o)
          else
            Message("SubscribeArray", ErrorLevels.Error, "cannot call a nil function")
          end
        end
        --if enable handle initial state
        if EnableInitialHandling then
          --make sure some dummy actually defined a function
          if func ~= nil then
            func(index, object)
          else
            Message("SubscribeArray", ErrorLevels.Error, "cannot call a nil function")
          end
        end
      end
    else
      Message("SubscribeArray", ErrorLevels.Fatal, "cannot loop through non-table object")
    end
  end

  function SubscribeControl(control, func)
    control.EventHandler = func
  end

  function ResetArray(array)
    if type(array) == "table" then
      for index, object in pairs(array) do
        object.IsDisabled = false
        object.IsInvisible = false
      end
    else
      Message("ResetArray", ErrorLevels.Fatal, "cannot loop through non-table object")
    end
  end

  function SetDebuggingDefaults()
    -- sync debug control defaults to ErrorPrint defaults on first/virgin load
    local defaults = { false, false, true, true, true } -- DEBUG, INFO, WARN, ERROR, FATAL
    -- check if this is the first run
    local firstRun = true
    for index, object in pairs(Controls.debug_printing) do
      if Controls.debug_printing[index] and Controls.debug_printing[index].Boolean then firstRun = false end
    end

    if firstRun then
      for index, object in pairs(Controls.debug_printing) do
        if Controls.debug_printing[index] then Controls.debug_printing[index].Boolean = defaults[index] end
      end
    end
  end

  --- INIT

  function Initialize()
    Startup = true

    InputSourceMap[0] = 0

    SetDebuggingDefaults()

    SubscribeArray(Controls.debug_printing, OnDebugMessagingChanged)

    ResetArray(Controls.source_name)
    ResetArray(Controls.destination_name)
    ResetArray(Controls.source_has_secondary_output)
    ResetArray(Controls.source_secondary_output)
    ResetArray(Controls.source_secondary_output_destination)
    ResetArray(Controls.destination_auto_route_ignore)

    SubscribeArray(Controls.source_select, OnSourceSelected)
    SubscribeArray(Controls.source_matrix_input, OnSourceMatrixInputChanged)
    SubscribeArray(Controls.source_name, OnSourceNameChanged)
    SubscribeArray(Controls.destination_name, OnDestinationNameChanged)
    SubscribeArray(Controls.send_to_destination, OnDestinationTouched)
    SubscribeArray(Controls.send_to_destination_value, OnDestinationInputChanged)
    SubscribeArray(Controls.source_has_secondary_output, OnSourceHasSecondaryOutputChanged)
    SubscribeArray(Controls.source_secondary_output, OnSourceSecondaryOutputValueChanged)
    SubscribeArray(Controls.source_secondary_output_destination, OnSourceSecondaryOutputDestinationsChanged)
    SubscribeArray(Controls.destination_auto_route_ignore, OnDestinationIgnoreAutoRouteSourceChanged)
    SubscribeArray(Controls.source_button_label, OnSourceButtonLabelChanged)
    SubscribeArray(Controls.destination_button_label, OnDestinationButtonLabelChanged)
    SubscribeArray(Controls.destination_to_follow_enabled, OnDestinationToFollowEnableChanged)
    SubscribeArray(Controls.destination_to_follow, OnDestinationToFollowChanged)

    SubscribeArray(Controls.source_visible, OnSourceVisibilityChanged)
    SubscribeArray(Controls.destination_visible, OnDestinationVisibilityChanged)

    SubscribeControl(Controls.system_off_triggered, OnSystemPowerOff)
    SubscribeControl(Controls.use_system_off_trigger, OnUseSystemOffTriggerChanged)
    SubscribeControl(Controls.system_off_route_value, OnSystemOffRouteValueChanged)

    Startup = false
  end

  --- RUNTIME

  Initialize()

end
