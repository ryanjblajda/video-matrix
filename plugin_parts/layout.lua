function GetVerticalStartPosition(margin, start, height)
  return margin + start + height
end

function GetHorizontalStartPosition(margin, start, width)
  return margin + start + width
end

function InsertLabel(graphics, text, x, y, w, h, size)
  table.insert(graphics, {
    Type = "Label",
    Text = text,
    HTextAlign = "Left",
    Position = { x, y },
    Size = { w, h or 16 },
    FontSize = size or 11,
  })
end

function InsertGroupBox(graphics, text, x, y, w, h)
  table.insert(graphics, {
    Type = "GroupBox",
    Text = text,
    HTextAlign = "Left",
    Fill = { 235, 235, 235 },
    CornerRadius = 4,
    StrokeColor = { 120, 120, 120 },
    Position = { x, y },
    Size = { w, h },
  })
end

function GeneratePageRouting(props)
  local layout = {}
  local graphics = {}

  local srcCount = props["Source Count"].Value
  local dstCount = props["Destination Count"].Value

  local margin = 10
  local rowH = 20
  local rowGap = 4
  local colGap = 10
  local groupPadX = 10
  local groupPadY = 30

  -- Sources (Select) group
  local srcX = margin
  local srcY = margin
  local srcColSelectW = 50
  local srcColNameW = 160
  local srcColInputW = 80
  local srcW = groupPadX + srcColSelectW + colGap + srcColNameW + colGap + groupPadX
  local srcRowsH = (srcCount * rowH) + ((srcCount - 1) * rowGap)
  local srcH = groupPadY + 20 + srcRowsH + margin

  InsertGroupBox(graphics, "Source Select", srcX, srcY, srcW, srcH)

  local headerY = GetVerticalStartPosition(0, srcY, 28)
  local colX = GetHorizontalStartPosition(0, srcX, groupPadX)
  InsertLabel(graphics, "Selected", colX, headerY, srcColSelectW, 16)
  colX = GetHorizontalStartPosition(colGap, colX, srcColSelectW)
  InsertLabel(graphics, "Name", colX, headerY, srcColNameW, 16)
  colX = GetHorizontalStartPosition(colGap, colX, srcColNameW)
  --InsertLabel(graphics, "Matrix Input", colX, headerY, srcColInputW, 16)

  local rowY = GetVerticalStartPosition(4, headerY, 16)
  for i = 1, srcCount do
    local x = GetHorizontalStartPosition(0, srcX, groupPadX)

    layout["source_select " .. i] = {
      PrettyName = "Source " .. i .. "~Select",
      Style = "Button",
      Position = { x, rowY },
      Size = { srcColSelectW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, srcColSelectW)

    layout["source_name " .. i] = {
      PrettyName = "Source " .. i .. "~Name",
      Style = "Text",
      Position = { x, rowY },
      Size = { srcColNameW, 16 },
      IsReadOnly = true
    }
    x = GetHorizontalStartPosition(colGap, x, srcColNameW)

    --[[layout["source_matrix_input " .. i] = {
      PrettyName = "Source " .. i .. "~Matrix Input",
      Style = "Text",
      Position = { x, rowY },
      Size = { srcColInputW, 16 },
    }]]--

    rowY = GetVerticalStartPosition(rowGap, rowY, rowH - 4)
  end

  -- Selection summary group (below sources)
  local selX = srcX
  local selY = GetVerticalStartPosition(margin, srcY, srcH)
  local selW = srcW
  local selH = 90
  InsertGroupBox(graphics, "Selected Source", selX, selY, selW, selH)

  local selLabelX = GetHorizontalStartPosition(0, selX, groupPadX)
  local selValueX = GetHorizontalStartPosition(colGap, selLabelX, 140)
  local selRowY = GetVerticalStartPosition(0, selY, groupPadY)

  InsertLabel(graphics, "Selected Source Details", selLabelX, selRowY, 140, 16)
  layout["source_selected"] = {
    PrettyName = "Selected Source",
    Style = "Text",
    Position = { selValueX, selRowY },
    Size = { 80, 16 },
  }

  selRowY = GetVerticalStartPosition(8, selRowY, 16)
  InsertLabel(graphics, "Selected Matrix Input", selLabelX, selRowY, 140, 16)
  layout["source_selected_matrix_input"] = {
    PrettyName = "Selected Source Matrix Input",
    Style = "Text",
    Position = { selValueX, selRowY },
    Size = { 80, 16 },
  }

  -- Destinations (Route) group
  local dstX = GetHorizontalStartPosition(margin, srcX, srcW)
  local dstY = margin
  local dstColSendW = 45
  local dstColNameW = 160
  local dstColCurrentW = 160
  local dstColRoutedW = 80
  local dstColLedW = 35
  local dstColIgnoreW = 120
  local dstW = groupPadX + dstColSendW + colGap + dstColNameW + colGap + dstColCurrentW + colGap + dstColRoutedW + colGap + dstColLedW + groupPadX
  local dstRowsH = (dstCount * rowH) + ((dstCount - 1) * rowGap)
  local dstH = groupPadY + 20 + dstRowsH + margin

  InsertGroupBox(graphics, "Destination Routing", dstX, dstY, dstW, dstH)

  local dstHeaderY = GetVerticalStartPosition(0, dstY, 28)
  local dx = GetHorizontalStartPosition(0, dstX, groupPadX)
  InsertLabel(graphics, "Send", dx, dstHeaderY, dstColSendW, 16)
  dx = GetHorizontalStartPosition(colGap, dx, dstColSendW)
  InsertLabel(graphics, "Name", dx, dstHeaderY, dstColNameW, 16)
  dx = GetHorizontalStartPosition(colGap, dx, dstColNameW)
  InsertLabel(graphics, "Current Source", dx, dstHeaderY, dstColCurrentW, 16)
  dx = GetHorizontalStartPosition(colGap, dx, dstColCurrentW)
  InsertLabel(graphics, "Routed Input", dx, dstHeaderY, dstColRoutedW, 16)
  dx = GetHorizontalStartPosition(colGap, dx, dstColRoutedW)
  InsertLabel(graphics, "Route", dx, dstHeaderY, dstColLedW, 16)
  dx = GetHorizontalStartPosition(colGap, dx, dstColLedW)
  --InsertLabel(graphics, "Ignore Auto Route", dx, dstHeaderY, dstColIgnoreW, 16)

  local dstRowY = GetVerticalStartPosition(4, dstHeaderY, 16)
  for i = 1, dstCount do
    local x = GetHorizontalStartPosition(0, dstX, groupPadX)

    layout["send_to_destination " .. i] = {
      PrettyName = "Destination " .. i .. "~Send",
      Style = "Button",
      Position = { x, dstRowY },
      Size = { dstColSendW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dstColSendW)

    layout["destination_name " .. i] = {
      PrettyName = "Destination " .. i .. "~Name",
      Style = "Text",
      Position = { x, dstRowY },
      Size = { dstColNameW, 16 },
      IsReadOnly = true
    }
    x = GetHorizontalStartPosition(colGap, x, dstColNameW)

    layout["send_to_destination_name " .. i] = {
      PrettyName = "Destination " .. i .. "~Current Source Name",
      Style = "Text",
      Position = { x, dstRowY },
      Size = { dstColCurrentW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dstColCurrentW)

    layout["send_to_destination_value " .. i] = {
      PrettyName = "Destination " .. i .. "~Routed Input Value",
      Style = "Text",
      Position = { x, dstRowY },
      Size = { dstColRoutedW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dstColRoutedW)

    layout["send_to_destination_os " .. i] = {
      PrettyName = "Destination " .. i .. "~Route LED",
      Style = "Led",
      Position = { x + 8, dstRowY },
      Size = { 16, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dstColLedW)

    --[[layout["destination_auto_route_ignore " .. i] = {
      PrettyName = "Destination " .. i .. "~Ignore Auto Route",
      Style = "Button",
      Position = { x, dstRowY },
      Size = { dstColIgnoreW, 16 },
    }]]--

    dstRowY = GetVerticalStartPosition(rowGap, dstRowY, rowH - 4)
  end

  return layout, graphics
end

function GeneratePageSetup(props)
  local layout = {}
  local graphics = {}

  local srcCount = props["Source Count"].Value
  local dstCount = props["Destination Count"].Value

  local margin = 10
  local rowH = 20
  local rowGap = 4
  local colGap = 10
  local groupPadX = 10
  local groupPadY = 30

  -- Source Setup group
  local srcX = margin
  local srcY = margin

  local colVisibleW = 50
  local colNameW = 150
  local colBtnLabelW = 150
  local colLabelW = 150
  local colMatrixInW = 70
  local colHas2ndW = 90
  local col2ndSourceW = 120
  local col2ndDestW = 220

  local srcW = groupPadX + colVisibleW + colGap + colNameW + colGap + colBtnLabelW + colGap + colLabelW + colGap + colMatrixInW + colGap + colHas2ndW + colGap + col2ndSourceW + colGap + col2ndDestW + groupPadX
  local srcRowsH = (srcCount * rowH) + ((srcCount - 1) * rowGap)
  local srcH = groupPadY + 20 + srcRowsH + margin

  InsertGroupBox(graphics, "Sources", srcX, srcY, srcW, srcH)

  local headerY = GetVerticalStartPosition(0, srcY, 28)
  local x = GetHorizontalStartPosition(0, srcX, groupPadX)
  InsertLabel(graphics, "Visible", x, headerY, colVisibleW, 16)
  x = GetHorizontalStartPosition(colGap, x, colVisibleW)
  InsertLabel(graphics, "Name", x, headerY, colNameW, 16)
  x = GetHorizontalStartPosition(colGap, x, colNameW)
  InsertLabel(graphics, "Button Label", x, headerY, colBtnLabelW, 16)
  x = GetHorizontalStartPosition(colGap, x, colBtnLabelW)
  InsertLabel(graphics, "Name (Output)", x, headerY, colLabelW, 16)
  x = GetHorizontalStartPosition(colGap, x, colLabelW)
  InsertLabel(graphics, "Matrix Input", x, headerY, colMatrixInW, 16)
  x = GetHorizontalStartPosition(colGap, x, colMatrixInW)
  InsertLabel(graphics, "Has Secondary", x, headerY, colHas2ndW, 16)
  x = GetHorizontalStartPosition(colGap, x, colHas2ndW)
  InsertLabel(graphics, "Secondary Source", x, headerY, col2ndSourceW, 16)
  x = GetHorizontalStartPosition(colGap, x, col2ndSourceW)
  InsertLabel(graphics, "Secondary Output Destinations (e.g. 1 2 5)", x, headerY, col2ndDestW, 16)

  local rowY = GetVerticalStartPosition(4, headerY, 16)
  for i = 1, srcCount do
    x = GetHorizontalStartPosition(0, srcX, groupPadX)

    layout["source_visible " .. i] = {
      PrettyName = "Source " .. i .. "~Visible",
      Style = "Button",
      Position = { x, rowY },
      Size = { colVisibleW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, colVisibleW)

    layout["source_name " .. i] = {
      PrettyName = "Source " .. i .. "~Name",
      Style = "Text",
      Position = { x, rowY },
      Size = { colNameW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, colNameW)

    layout["source_button_label " .. i] = {
      PrettyName = "Source " .. i .. "~Button Label",
      Style = "Text",
      Position = { x, rowY },
      Size = { colBtnLabelW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, colBtnLabelW)

    layout["source_label " .. i] = {
      PrettyName = "Source " .. i .. "~Label",
      Style = "Text",
      Position = { x, rowY },
      Size = { colLabelW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, colLabelW)

    layout["source_matrix_input " .. i] = {
      PrettyName = "Source " .. i .. "~Matrix Input",
      Style = "Text",
      Position = { x, rowY },
      Size = { colMatrixInW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, colMatrixInW)

    layout["source_has_secondary_output " .. i] = {
      PrettyName = "Source " .. i .. "~Has Secondary Output",
      Style = "Button",
      Position = { x , rowY },
      Size = { colHas2ndW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, colHas2ndW)

    layout["source_secondary_output " .. i] = {
      PrettyName = "Source " .. i .. "~Secondary Output Source",
      Style = "Text",
      Position = { x, rowY },
      Size = { col2ndSourceW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, col2ndSourceW)

    layout["source_secondary_output_destination " .. i] = {
      PrettyName = "Source " .. i .. "~Secondary Output Destinations",
      Style = "Text",
      Position = { x, rowY },
      Size = { col2ndDestW, 16 },
    }

    rowY = GetVerticalStartPosition(rowGap, rowY, rowH - 4)
  end

  -- Destination Setup group
  local dstX = margin
  local dstY = GetVerticalStartPosition(margin, srcY, srcH)

  local dColVisibleW = 50
  local dColNameW = 150
  local dColBtnLabelW = 150
  local dColLabelW = 150
  local dColIgnoreW = 110
  local dColFollowEnW = 90
  local dColFollowDestW = 100

  local dstW = groupPadX + dColVisibleW + colGap + dColNameW + colGap + dColBtnLabelW + colGap + dColLabelW + colGap + dColIgnoreW + colGap + dColFollowEnW + colGap + dColFollowDestW + groupPadX
  local dstRowsH = (dstCount * rowH) + ((dstCount - 1) * rowGap)
  local dstH = groupPadY + 20 + dstRowsH + margin

  InsertGroupBox(graphics, "Destination", dstX, dstY, dstW, dstH)

  local dHeaderY = GetVerticalStartPosition(0, dstY, 28)
  x = GetHorizontalStartPosition(0, dstX, groupPadX)
  InsertLabel(graphics, "Visible", x, dHeaderY, dColVisibleW, 16)
  x = GetHorizontalStartPosition(colGap, x, dColVisibleW)
  InsertLabel(graphics, "Name", x, dHeaderY, dColNameW, 16)
  x = GetHorizontalStartPosition(colGap, x, dColNameW)
  InsertLabel(graphics, "Button Label", x, dHeaderY, dColBtnLabelW, 16)
  x = GetHorizontalStartPosition(colGap, x, dColBtnLabelW)
  InsertLabel(graphics, "Name (Output)", x, dHeaderY, dColLabelW, 16)
  x = GetHorizontalStartPosition(colGap, x, dColLabelW)
  InsertLabel(graphics, "Ignore Auto Route", x, dHeaderY, dColIgnoreW, 16)
  x = GetHorizontalStartPosition(colGap, x, dColIgnoreW)
  InsertLabel(graphics, "Follow Enable", x, dHeaderY, dColFollowEnW, 16)
  x = GetHorizontalStartPosition(colGap, x, dColFollowEnW)
  InsertLabel(graphics, "Follow Destination", x, dHeaderY, dColFollowDestW, 16)

  local dRowY = GetVerticalStartPosition(4, dHeaderY, 16)
  for i = 1, dstCount do
    x = GetHorizontalStartPosition(0, dstX, groupPadX)

    layout["destination_visible " .. i] = {
      PrettyName = "Destination " .. i .. "~Visible",
      Style = "Button",
      Position = { x, dRowY },
      Size = { dColVisibleW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dColVisibleW)

    layout["destination_name " .. i] = {
      PrettyName = "Destination " .. i .. "~Name",
      Style = "Text",
      Position = { x, dRowY },
      Size = { dColNameW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dColNameW)

    layout["destination_button_label " .. i] = {
      PrettyName = "Destination " .. i .. "~Button Label",
      Style = "Text",
      Position = { x, dRowY },
      Size = { dColBtnLabelW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dColBtnLabelW)

    layout["destination_label " .. i] = {
      PrettyName = "Destination " .. i .. "~Label",
      Style = "Text",
      Position = { x, dRowY },
      Size = { dColLabelW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dColLabelW)

    layout["destination_auto_route_ignore " .. i] = {
      PrettyName = "Destination " .. i .. "~Ignore Auto Route",
      Style = "Button",
      Position = { x, dRowY },
      Size = { dColIgnoreW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dColIgnoreW)

    layout["destination_to_follow_enabled " .. i] = {
      PrettyName = "Destination " .. i .. "~Follow Enabled",
      Style = "Button",
      Position = { x, dRowY },
      Size = { dColFollowEnW, 16 },
    }
    x = GetHorizontalStartPosition(colGap, x, dColFollowEnW)

    layout["destination_to_follow " .. i] = {
      PrettyName = "Destination " .. i .. "~Follow Destination",
      Style = "Text",
      Position = { x, dRowY },
      Size = { dColFollowDestW, 16 },
    }

    dRowY = GetVerticalStartPosition(rowGap, dRowY, rowH - 4)
  end

  return layout, graphics
end

function GeneratePageSystemDebug(props)
  local layout = {}
  local graphics = {}

  local margin = 10
  local groupPadX = 10
  local rowH = 20
  local rowGap = 10
  local labelW = 170
  local controlW = 80

  -- Routing / System Off group
  local sysX = margin
  local sysY = margin
  local sysW = groupPadX + labelW + margin + controlW + groupPadX
  local sysH = 160
  InsertGroupBox(graphics, "Routing / System Off", sysX, sysY, sysW, sysH)

  local labelX = GetHorizontalStartPosition(0, sysX, groupPadX)
  local controlX = GetHorizontalStartPosition(margin, labelX, labelW)
  local rowY = GetVerticalStartPosition(0, sysY, 35)

  InsertLabel(graphics, "Enable Auto Routing", labelX, rowY, labelW, 16)
  layout["enable_auto_routing"] = {
    PrettyName = "Enable Auto Routing",
    Style = "Button",
    Position = { controlX, rowY - 1 },
    Size = { 36, 18 },
  }

  rowY = GetVerticalStartPosition(rowGap, rowY, rowH)
  InsertLabel(graphics, "Use System Off Trigger", labelX, rowY, labelW, 16)
  layout["use_system_off_trigger"] = {
    PrettyName = "Use System Off Trigger",
    Style = "Button",
    Position = { controlX, rowY - 1 },
    Size = { 36, 18 },
  }

  rowY = GetVerticalStartPosition(rowGap, rowY, rowH)
  InsertLabel(graphics, "System Off Trigger", labelX, rowY, labelW, 16)
  layout["system_off_triggered"] = {
    PrettyName = "System Off Triggered",
    Style = "Button",
    Position = { controlX, rowY - 1 },
    Size = { 36, 18 },
  }

  rowY = GetVerticalStartPosition(rowGap, rowY, rowH)
  InsertLabel(graphics, "System Off Route Source", labelX, rowY, labelW, 16)
  layout["system_off_route_value"] = {
    PrettyName = "System Off Route Value",
    Style = "Text",
    Position = { controlX, rowY - 1 },
    Size = { controlW, 18 },
  }

  -- Debug Printing group
  local dbgX = GetHorizontalStartPosition(margin, sysX, sysW)
  local dbgY = margin
  local dbgLabelW = 70
  local dbgW = groupPadX + dbgLabelW + margin + 50 + groupPadX
  local dbgH = 180
  InsertGroupBox(graphics, "Debug Printing", dbgX, dbgY, dbgW, dbgH)

  local dbgLabelX = GetHorizontalStartPosition(0, dbgX, groupPadX)
  local dbgControlX = GetHorizontalStartPosition(margin, dbgLabelX, dbgLabelW)
  local dbgRowY = GetVerticalStartPosition(0, dbgY, 35)
  local labels = { "DEBUG", "INFO", "WARN", "ERROR", "FATAL" }

  for i = 1, 5 do
    InsertLabel(graphics, labels[i], dbgLabelX, dbgRowY, dbgLabelW, 16)
    layout["debug_printing " .. i] = {
      PrettyName = "Debug Print~" .. labels[i],
      Style = "Button",
      Position = { dbgControlX, dbgRowY - 1 },
      Size = { 36, 18 },
    }
    dbgRowY = GetVerticalStartPosition(8, dbgRowY, 18)
  end

  return layout, graphics
end

function GetControlLayout(props)
  local layout = {}
  local graphics = {}

  local CurrentPage = PageNames[props["page_index"].Value]

  if CurrentPage == "Routing" then
    layout, graphics = GeneratePageRouting(props)
  elseif CurrentPage == "Setup" then
    layout, graphics = GeneratePageSetup(props)
  elseif CurrentPage == "System/Debug" then
    layout, graphics = GeneratePageSystemDebug(props)
  end

  return layout, graphics
end
