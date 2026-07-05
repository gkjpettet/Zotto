#tag Class
Protected Class AppearanceFontListbox
Inherits DesktopListbox
	#tag Event
		Function CellKeyDown(row as Integer, column as Integer, key as String) As Boolean
		  /// Handles key presses in editable cells.
		  
		  #Pragma Unused row
		  #Pragma Unused key
		  
		  // Only handle font size column (column 1).
		  If column <> 1 Then Return False
		  
		  Return False
		  
		End Function
	#tag EndEvent

	#tag Event
		Sub CellTextChanged(row As Integer, column As Integer)
		  /// Handles text changes in the font size column (column 2).

		  // Only handle font size column (column 2).
		  If column <> 2 Then Return
		  If row < 0 Or row > Self.LastRowIndex Then Return

		  // Get the new size value.
		  Var newSizeStr As String = Self.CellTextAt(row, column)
		  Var newSize As Integer = Val(newSizeStr)

		  // Enforce minimum font size.
		  If newSize < MIN_FONT_SIZE Then
		    newSize = MIN_FONT_SIZE
		    Self.CellTextAt(row, column) = Str(newSize)
		  End If

		  // Enforce maximum font size.
		  If newSize > MAX_FONT_SIZE Then
		    newSize = MAX_FONT_SIZE
		    Self.CellTextAt(row, column) = Str(newSize)
		  End If

		  // Notify about the font change via NotificationCentre.
		  Var propertyKey As String = Self.RowTagAt(row)
		  Var fontFamily As String = Self.CellTextAt(row, 1)
		  Var info As New Dictionary
		  info.Value("propertyKey") = propertyKey
		  info.Value("fontFamily") = fontFamily
		  info.Value("fontSize") = newSize
		  NotificationCentre.Send(Self, "FontListbox.FontChanged", info)

		End Sub
	#tag EndEvent

	#tag Event
		Function MouseDown(x As Integer, y As Integer) As Boolean
		  /// Handles clicks on rows to select fonts or edit sizes.

		  // Determine which row was clicked.
		  Var clickedRow As Integer = Self.RowFromXY(x, y)
		  If clickedRow < 0 Or clickedRow > Self.LastRowIndex Then Return False

		  // Calculate column boundaries based on ColumnWidths "100, *, 60".
		  // Column 0: Font class (first 100 pixels) - no action.
		  // Column 1: Font name (middle, flexible) - show font picker.
		  // Column 2: Font size (last 60 pixels) - enable editing.
		  Var sizeColumnLeft As Integer = Self.Width - 60
		  Var fontNameColumnLeft As Integer = 100

		  If x >= sizeColumnLeft Then
		    // Click in size column (column 2) - enable editing.
		    Self.EditCellAt(clickedRow, 2)
		    Return True
		  ElseIf x >= fontNameColumnLeft Then
		    // Click in font name column (column 1) - show font picker.
		    ShowFontPicker(clickedRow)
		    Return True
		  Else
		    // Click in font class column (column 0) - just select the row.
		    Self.SelectedRowIndex = clickedRow
		    Return True
		  End If

		End Function
	#tag EndEvent

	#tag Event
		Function PaintCellText(g as Graphics, row as Integer, column as Integer, x as Integer, y as Integer) As Boolean
		  /// Paints custom content for cells.

		  If row < 0 Or row > Self.LastRowIndex Then Return False

		  If column = 1 Then
		    // Font name column - draw with the actual font for preview.
		    Var fontFamily As String = Self.CellTextAt(row, 1)

		    // Use system-appropriate text color.
		    g.DrawingColor = If(Self.SelectedRowIndex = row, Color.SelectedTextColor, Color.TextColor)

		    // Try to use the actual font for display.
		    Var originalFont As String = g.FontName
		    If fontFamily <> "System" Then
		      g.FontName = fontFamily
		    End If
		    g.DrawText(fontFamily, x, y)
		    g.FontName = originalFont

		    Return True
		  End If

		  Return False

		End Function
	#tag EndEvent


	#tag Method, Flags = &h0, Description = 4164647320612066F6E7420726F7720746F20746865206C697374626F782
		Sub AddFontRow(propertyKey As String, displayName As String, fontFamily As String, fontSize As Integer)
		  /// Adds a font row to the listbox.
		  ///
		  /// `propertyKey` - The Theme property name (e.g., "FontUIFamily", "FontCodeFamily").
		  /// `displayName` - The human-readable name (e.g., "UI", "Code").
		  /// `fontFamily` - The current font family name.
		  /// `fontSize` - The current font size.

		  // Column 0: Font class, Column 1: Font name, Column 2: Font size.
		  Self.AddRow(displayName, fontFamily, Str(fontSize))

		  // Store the property key in the row tag.
		  Self.RowTagAt(Self.LastRowIndex) = propertyKey

		  // Make the size column (column 2) editable.
		  Self.CellTypeAt(Self.LastRowIndex, 2) = DesktopListBox.CellTypes.TextField

		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436C6561727320616C6C20726F77732066726F6D2074686520C697374626F782
		Sub ClearFonts()
		  /// Clears all rows from the listbox.
		  
		  Self.RemoveAllRows
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F6620617661696C61626C6520666F6E7473207468617420776F726B2077656C6C206163726F737320706C6174666F726D732E
		Shared Function GetAvailableFonts() As String()
		  /// Returns an array of available fonts that work well across platforms.
		  /// Fonts are organized with cross-platform options first.

		  Var fonts() As String

		  // System font - uses the platform's native UI font.
		  fonts.Add("System")

		  // Cross-platform monospace fonts (good for code).
		  fonts.Add("Consolas")         // Windows native, good fallback on Mac.
		  fonts.Add("Courier New")      // Available everywhere.

		  // macOS-specific monospace fonts.
		  fonts.Add("SF Mono")          // macOS 10.12+
		  fonts.Add("Menlo")            // macOS
		  fonts.Add("Monaco")           // macOS

		  // Downloadable/installable monospace fonts (may not be present).
		  fonts.Add("Fira Code")
		  fonts.Add("Source Code Pro")
		  fonts.Add("JetBrains Mono")

		  // Cross-platform sans-serif fonts (good for UI/conversation).
		  fonts.Add("Arial")            // Available everywhere.
		  fonts.Add("Verdana")          // Available everywhere.
		  fonts.Add("Tahoma")           // Available everywhere.

		  // Windows-specific sans-serif fonts.
		  fonts.Add("Segoe UI")         // Windows Vista+

		  // macOS-specific sans-serif fonts.
		  fonts.Add("SF Pro")           // macOS 10.11+
		  fonts.Add("Helvetica Neue")   // macOS
		  fonts.Add("Helvetica")        // macOS

		  // Downloadable/installable sans-serif fonts (may not be present).
		  fonts.Add("Roboto")
		  fonts.Add("Open Sans")

		  // Cross-platform serif fonts.
		  fonts.Add("Times New Roman")
		  fonts.Add("Georgia")

		  Return fonts

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4765747320746865020666F6E7420066616D696C7920666F72206120676976656E20726F772E
		Function GetFontFamilyForRow(row As Integer) As String
		  /// Gets the font family for a given row (from column 1).

		  If row < 0 Or row > Self.LastRowIndex Then Return ""

		  Return Self.CellTextAt(row, 1)

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4765747320746865020666F6E742073697A6520666F72206120676976656E20726F772
		Function GetFontSizeForRow(row As Integer) As Integer
		  /// Gets the font size for a given row (from column 2).

		  If row < 0 Or row > Self.LastRowIndex Then Return 14

		  Return Val(Self.CellTextAt(row, 2))

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4765747320746865020706265727479206B657920666F72206120676976656E20726F772
		Function GetPropertyKeyForRow(row As Integer) As String
		  /// Gets the property key for a given row (from row tag).

		  If row < 0 Or row > Self.LastRowIndex Then Return ""

		  Var tagValue As Variant = Self.RowTagAt(row)
		  If tagValue = Nil Then Return ""

		  Return tagValue.StringValue

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53686F777320612073696D706C65206469616C6F6720746F2073656C65637420612066F6E742066726F6D2074686520617661696C61626C65206C6973742
		Private Function SelectFontFromList(currentFont As String) As String
		  /// Shows a simple dialog to select a font from the available list.
		  /// Returns the selected font name, or empty string if cancelled.
		  
		  Var fonts() As String = GetAvailableFonts
		  
		  // Use MessageBox with input dialog simulation.
		  // Since Xojo doesn't have a simple popup dialog, we'll use an input list approach.
		  
		  // Build a numbered list of fonts.
		  Var listItems() As String
		  Var currentIndex As Integer = 0
		  For i As Integer = 0 To fonts.LastIndex
		    listItems.Add(fonts(i))
		    If fonts(i) = currentFont Then
		      currentIndex = i
		    End If
		  Next
		  
		  // Use the system's standard input dialog.
		  Var dialog As New SelectFontDialog(listItems, currentIndex)
		  dialog.ShowModal
		  
		  If dialog.WasCancelled Then
		    Return ""
		  Else
		    Return dialog.SelectedFont
		  End If
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53686F777320612066F6E74207069636B657220706F70757020666F722074686520676976656E20726F772
		Private Sub ShowFontPicker(row As Integer)
		  /// Shows a font picker popup for the given row.

		  If row < 0 Or row > Self.LastRowIndex Then Return

		  // Get current font family from column 1.
		  Var currentFont As String = Self.CellTextAt(row, 1)

		  // Show a font selection dialog.
		  Var selectedFont As String = SelectFontFromList(currentFont)
		  If selectedFont = "" Or selectedFont = currentFont Then Return

		  // Update the cell with the new font.
		  Self.CellTextAt(row, 1) = selectedFont

		  // Update the display.
		  Self.Refresh

		  // Notify about the font change via NotificationCentre.
		  Var propertyKey As String = Self.RowTagAt(row).StringValue
		  Var fontSize As Integer = Val(Self.CellTextAt(row, 2))
		  Var info As New Dictionary
		  info.Value("propertyKey") = propertyKey
		  info.Value("fontFamily") = selectedFont
		  info.Value("fontSize") = fontSize
		  NotificationCentre.Send(Self, "FontListbox.FontChanged", info)

		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 5570646174657320616C6C20666F6E74732066726F6D206120676976656E207468656D652E
		Sub UpdateFontsFromTheme(theme As Theme)
		  /// Updates all fonts from a given theme.
		  ///
		  /// `theme` - The theme to read fonts from.
		  
		  If theme = Nil Then Return
		  
		  Self.ClearFonts
		  
		  // Add font rows for each font category.
		  Self.AddFontRow("FontUI", "UI", theme.FontUIFamily, theme.FontUISize)
		  Self.AddFontRow("FontSmallUI", "Small UI", theme.FontSmallUIFamily, theme.FontSmallUISize)
		  Self.AddFontRow("FontConversation", "Conversation", theme.FontConversationFamily, theme.FontConversationSize)
		  Self.AddFontRow("FontCode", "Code", theme.FontCodeFamily, theme.FontCodeSize)
		  
		End Sub
	#tag EndMethod


	#tag Constant, Name = MAX_FONT_SIZE, Type = Double, Dynamic = False, Default = \"72", Scope = Private, Description = 4D6178696D756D20616C6C6F77656420666F6E742073697A6520696E20706978656C732E
	#tag EndConstant

	#tag Constant, Name = MIN_FONT_SIZE, Type = Double, Dynamic = False, Default = \"8", Scope = Private, Description = 4D696E696D756D20616C6C6F77656420666F6E742073697A6520696E20706978656C732E
	#tag EndConstant


	#tag ViewBehavior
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
			InitialValue="3"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ColumnWidths"
			Visible=true
			Group="Appearance"
			InitialValue="100, *, 60"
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
