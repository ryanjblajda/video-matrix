function GetProperties()
  local props = {
    {
      Name = "Source Count",
      Type = "integer",
      Min = 1,
      Max = 128,
      Value = 8,
    },
    {
      Name = "Destination Count",
      Type = "integer",
      Min = 1,
      Max = 128,
      Value = 8,
    },
  }

  return props
end
