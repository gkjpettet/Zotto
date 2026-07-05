#tag Class
Protected Class AppearanceColourListbox
Inherits DesktopListbox
	#tag Event
		Function MouseDown(x As Integer, y As Integer) As Boolean
		  /// Handles clicks on the colour swatch column to open the colour picker.
		  
		  // Determine which row was clicked.
		  Var clickedRow As Integer = Self.RowFromXY(x, y)
		  If clickedRow < 0 Or clickedRow > Self.LastRowIndex Then Return False
		  
		  // Check if the click is in the colour column (column 1).
		  // Column 0 takes up most of the width, column 1 is the last 100 pixels.
		  Var colourColumnLeft As Integer = Self.Width - 100
		  If x < colourColumnLeft Then Return False
		  
		  // Get the current colour for this row.
		  Var tagValue As Variant = Self.RowTagAt(clickedRow)
		  If tagValue = Nil Or Not tagValue.IsArray Then Return False
		  
		  Var tagArray() As Variant = tagValue
		  If tagArray.Count < 2 Then Return False
		  
		  Var propertyKey As String = tagArray(0)
		  Var selectedColour As Color = tagArray(1)

		  // Open the native colour picker.
		  If Not Color.SelectedFromDialog(selectedColour, "Select Colour") Then
		    // User cancelled.
		    Return True
		  End If

		  // Update the colour in the tag.
		  tagArray(1) = selectedColour
		  Self.RowTagAt(clickedRow) = tagArray

		  // Invalidate to repaint.
		  Self.Refresh

		  // Raise the ColourChanged event.
		  RaiseEvent ColourChanged(propertyKey, selectedColour)

		  Return True
		  
		End Function
	#tag EndEvent

	#tag Event
		Function PaintCellText(g as Graphics, row as Integer, column as Integer, x as Integer, y as Integer) As Boolean
		  /// Paints custom content for cells - specifically the colour swatch in column 1.
		  
		  #Pragma Unused x
		  #Pragma Unused y
		  
		  // Only custom paint column 1 (the colour swatch column).
		  If column <> 1 Then Return False
		  
		  // Validate row index.
		  If row < 0 Or row > Self.LastRowIndex Then Return False
		  
		  // Get the colour for this row from the tag.
		  Var tagValue As Variant = Self.RowTagAt(row)
		  If tagValue = Nil Or Not tagValue.IsArray Then Return False
		  
		  Var tagArray() As Variant = tagValue
		  If tagArray.Count < 2 Then Return False
		  
		  Var colour As Color = tagArray(1)
		  
		  // Draw the colour swatch with a border.
		  Const kSwatchPadding As Integer = 4
		  Const kSwatchHeight As Integer = 20
		  
		  // Calculate swatch rectangle (centered vertically).
		  Var swatchLeft As Integer = kSwatchPadding
		  Var swatchTop As Integer = (g.Height - kSwatchHeight) / 2
		  Var swatchWidth As Integer = g.Width - (kSwatchPadding * 2)
		  
		  // Draw border.
		  g.DrawingColor = &c888888
		  g.DrawRectangle(swatchLeft, swatchTop, swatchWidth, kSwatchHeight)
		  
		  // Fill with the colour.
		  g.DrawingColor = colour
		  g.FillRectangle(swatchLeft + 1, swatchTop + 1, swatchWidth - 2, kSwatchHeight - 2)
		  
		  Return True
		  
		End Function
	#tag EndEvent


	#tag Method, Flags = &h0, Description = 416464732061207206F7720666F72206120636F6C6F757220070726F70657274792E
		Sub AddColourRow(propertyKey As String, displayName As String, colour As Color)
		  /// Adds a row for a colour property.
		  ///
		  /// `propertyKey` - The Theme property name (e.g., "BgPrimary", "SyntaxComment").
		  /// `displayName` - The human-readable name (e.g., "Background Primary", "Comment").
		  /// `colour` - The current colour value.
		  
		  Self.AddRow(displayName, "")
		  
		  // Store the property key and colour in the row tag as an array.
		  Var tagArray() As Variant
		  tagArray.Add(propertyKey)
		  tagArray.Add(colour)
		  Self.RowTagAt(Self.LastRowIndex) = tagArray
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436C6561727320616C6C20726F77732066726F6D2074068652006C697374626F782E
		Sub ClearColours()
		  /// Clears all rows from the listbox.
		  
		  Self.RemoveAllRows
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4765747320746865206306F6C6F757220666F72206120676976656E20726F772
		Function GetColourForRow(row As Integer) As Color
		  /// Gets the colour for a given row.
		  
		  If row < 0 Or row > Self.LastRowIndex Then Return Color.Black
		  
		  Var tagValue As Variant = Self.RowTagAt(row)
		  If tagValue = Nil Or Not tagValue.IsArray Then Return Color.Black
		  
		  Var tagArray() As Variant = tagValue
		  If tagArray.Count < 2 Then Return Color.Black
		  
		  Return tagArray(1)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 476574732074686502070726F7065727479206B657920666F72206120676976656E20726F772
		Function GetPropertyKeyForRow(row As Integer) As String
		  /// Gets the property key for a given row.
		  
		  If row < 0 Or row > Self.LastRowIndex Then Return ""
		  
		  Var tagValue As Variant = Self.RowTagAt(row)
		  If tagValue = Nil Or Not tagValue.IsArray Then Return ""
		  
		  Var tagArray() As Variant = tagValue
		  If tagArray.Count < 1 Then Return ""
		  
		  Return tagArray(0)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 5365747320746865020636EFBFBDEFBFBD57220666EFBFBD2206120676EFBFBD6656EFBFBD26EFBFBD72
		Sub SetColourForRow(row As Integer, colour As Color)
		  /// Sets the colour for a given row.
		  
		  If row < 0 Or row > Self.LastRowIndex Then Return
		  
		  Var tagValue As Variant = Self.RowTagAt(row)
		  If tagValue = Nil Or Not tagValue.IsArray Then Return
		  
		  Var tagArray() As Variant = tagValue
		  If tagArray.Count < 2 Then Return
		  
		  tagArray(1) = colour
		  Self.RowTagAt(row) = tagArray
		  
		  // Invalidate to repaint.
		  Self.Refresh
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 5570646174657320616C6C20636F6C6F7572732066726F6D206120676976656E207468656D652E
		Sub UpdateColoursFromTheme(theme As Theme, isThemeColours As Boolean)
		  /// Updates all colours from a given theme.
		  ///
		  /// `theme` - The theme to read colours from.
		  /// `isThemeColours` - True for theme colours (BgPrimary, etc.), False for syntax colours.
		  
		  If theme = Nil Then Return
		  
		  Self.ClearColours
		  
		  If isThemeColours Then
		    // Theme colours (15 properties) - sorted alphabetically by display name.
		    Self.AddColourRow("Accent", "Accent", theme.Accent)
		    Self.AddColourRow("AiAccent", "AI Accent", theme.AiAccent)
		    Self.AddColourRow("BgPrimary", "Background Primary", theme.BgPrimary)
		    Self.AddColourRow("BgSecondary", "Background Secondary", theme.BgSecondary)
		    Self.AddColourRow("BgTertiary", "Background Tertiary", theme.BgTertiary)
		    Self.AddColourRow("BorderColor", "Border Colour", theme.BorderColor)
		    Self.AddColourRow("ButtonText", "Button Text", theme.ButtonText)
		    Self.AddColourRow("Failure", "Failure", theme.Failure)
		    Self.AddColourRow("InputBg", "Input Background", theme.InputBg)
		    Self.AddColourRow("Success", "Success", theme.Success)
		    Self.AddColourRow("TextMuted", "Text Muted", theme.TextMuted)
		    Self.AddColourRow("TextPrimary", "Text Primary", theme.TextPrimary)
		    Self.AddColourRow("TextSecondary", "Text Secondary", theme.TextSecondary)
		    Self.AddColourRow("ThinkingAccent", "Thinking Accent", theme.ThinkingAccent)
		    Self.AddColourRow("ToolAccent", "Tool Accent", theme.ToolAccent)
		  Else
		    // Syntax highlighting colours (8 properties)
		    Self.AddColourRow("SyntaxComment", "Comment", theme.SyntaxComment)
		    Self.AddColourRow("SyntaxPunctuation", "Punctuation", theme.SyntaxPunctuation)
		    Self.AddColourRow("SyntaxNumber", "Number", theme.SyntaxNumber)
		    Self.AddColourRow("SyntaxString", "String", theme.SyntaxString)
		    Self.AddColourRow("SyntaxOperator", "Operator", theme.SyntaxOperator)
		    Self.AddColourRow("SyntaxKeyword", "Keyword", theme.SyntaxKeyword)
		    Self.AddColourRow("SyntaxFunction", "Function", theme.SyntaxFunction)
		    Self.AddColourRow("SyntaxVariable", "Variable", theme.SyntaxVariable)
		  End If
		  
		End Sub
	#tag EndMethod


	#tag Hook, Flags = &h0, Description = 5261697365642077068656E206120636F6C6F7572206973206368616E67656420627920746865207573657022E
		Event ColourChanged(propertyKey As String, newColour As Color)
	#tag EndHook


	#tag ViewBehavior
		#tag ViewProperty
			Name="Name"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Index"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Super"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Left"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Top"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Width"
			Visible=true
			Group="Position"
			InitialValue="100"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Height"
			Visible=true
			Group="Position"
			InitialValue="100"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockLeft"
			Visible=true
			Group="Position"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockTop"
			Visible=true
			Group="Position"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockRight"
			Visible=true
			Group="Position"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LockBottom"
			Visible=true
			Group="Position"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TabIndex"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TabPanelIndex"
			Visible=false
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TabStop"
			Visible=true
			Group="Position"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="_ScrollOffset"
			Visible=false
			Group="Appearance"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="_ScrollWidth"
			Visible=false
			Group="Appearance"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowAutoDeactivate"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasBorder"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ColumnCount"
			Visible=true
			Group="Appearance"
			InitialValue="1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ColumnWidths"
			Visible=true
			Group="Appearance"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="DefaultRowHeight"
			Visible=true
			Group="Appearance"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Enabled"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="GridLineStyle"
			Visible=true
			Group="Appearance"
			InitialValue="0"
			Type="GridLineStyles"
			EditorType="Enum"
			#tag EnumValues
				"0 - None"
				"1 - Horizontal"
				"2 - Vertical"
				"3 - Both"
			#tag EndEnumValues
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasHeader"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HeadingIndex"
			Visible=true
			Group="Appearance"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Tooltip"
			Visible=true
			Group="Appearance"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="InitialValue"
			Visible=true
			Group="Appearance"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasHorizontalScrollbar"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasVerticalScrollbar"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="DropIndicatorVisible"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Transparent"
			Visible=true
			Group="Appearance"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowFocusRing"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Visible"
			Visible=true
			Group="Appearance"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Bold"
			Visible=true
			Group="Font"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Italic"
			Visible=true
			Group="Font"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="FontName"
			Visible=true
			Group="Font"
			InitialValue="System"
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="FontSize"
			Visible=true
			Group="Font"
			InitialValue="0"
			Type="Single"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="FontUnit"
			Visible=true
			Group="Font"
			InitialValue="0"
			Type="FontUnits"
			EditorType="Enum"
			#tag EnumValues
				"0 - Default"
				"1 - Pixel"
				"2 - Point"
				"3 - Inch"
				"4 - Millimeter"
			#tag EndEnumValues
		#tag EndViewProperty
		#tag ViewProperty
			Name="Underline"
			Visible=true
			Group="Font"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowAutoHideScrollbars"
			Visible=true
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowResizableColumns"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowRowDragging"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowRowReordering"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowExpandableRows"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="RequiresSelection"
			Visible=true
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="RowSelectionType"
			Visible=true
			Group="Behavior"
			InitialValue="0"
			Type="RowSelectionTypes"
			EditorType="Enum"
			#tag EnumValues
				"0 - Single"
				"1 - Multiple"
			#tag EndEnumValues
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
